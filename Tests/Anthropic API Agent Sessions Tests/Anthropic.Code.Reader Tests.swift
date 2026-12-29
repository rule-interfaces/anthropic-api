#if Agent
    import Agent
    import Anthropic_API
    import Anthropic_API_Agent_Sessions
    import File_System_Test_Support
    import Testing

    @Suite struct `Anthropic.Code.Reader Tests` {
        static let id = "00000000-0000-4000-8000-000000000001"

        static func write(_ text: Swift.String, to path: File.Path, in folder: File.Directory) throws {
            try folder.create.recursive()
            try File(path).write.atomic([Byte](utf8: text).span)
        }

        @Test func `a title and folder are read beside a large tool output, under a runtime record`() throws {
            try File.Directory.temporary { home in
                let output = Swift.String(repeating: "x", count: 200_000)
                let line = """
                    {"type":"user","sessionId":"\(Self.id)","cwd":"/project","customTitle":"Fix the build","message":"\(output)"}

                    """
                let transcripts = File.Directory(Anthropic.Code.Transcript.folder(in: home).path / "-project")
                try Self.write(line, to: transcripts.path / "00000000-0000-4000-8000-000000000001.jsonl", in: transcripts)
                var reader = Anthropic.Code.Reader(home: home)
                let now = Time.Instant.realtime()
                let session = try #require(reader.read(at: now).first)
                #expect(session.title == "Fix the build")
                #expect(session.directory == Agent.Session.directory("/project"))
                #expect(session.state == .inactive)

                let record = """
                    {"sessionId":"\(Self.id)","pid":42,"name":"Build","status":"busy","statusUpdatedAt":\(now.seconds)}
                    """
                let runtimes = Anthropic.Code.Runtime.folder(in: home)
                try Self.write(record, to: runtimes.path / "42.json", in: runtimes)
                #expect(reader.read(at: now).map(\.state) == [.working])
            }
        }
    }
#endif
