#if Agent
    import Agent
    import Anthropic_API
    import Anthropic_API_Agent_Sessions
    import Byte
    import Testing

    @Suite struct `Anthropic.Code.Transcript Tests` {
        static let id = "00000000-0000-4000-8000-000000000001"

        static func transcript() throws -> Agent.Transcript {
            Agent.Transcript(
                session: Agent.Session(
                    id: try #require(Agent.Session.ID(id)),
                    provider: Anthropic.Code.provider,
                    title: "Unnamed",
                    updated: Time.Instant(secondsSinceUnixEpoch: 0),
                    basis: Anthropic.Code.Transcript.basis
                )
            )
        }

        @Test func `a line of the session gives its title, folder and time`() throws {
            var transcript = try Self.transcript()
            let line = """
                {"type":"user","timestamp":"2026-01-02T03:04:05Z","sessionId":"\(Self.id)","cwd":"/project","customTitle":"Fix the build"}
                """
            Anthropic.Code.Transcript.apply([Byte](utf8: line), to: &transcript)
            #expect(transcript.session.title == "Fix the build")
            #expect(transcript.session.directory == Agent.Session.directory("/project"))
            #expect(transcript.recorded != nil)
        }

        @Test func `an older line leaves the newest time`() throws {
            var transcript = try Self.transcript()
            for time in ["2026-01-02T03:04:05Z", "2026-01-01T00:00:00Z"] {
                let line = """
                    {"type":"user","timestamp":"\(time)","sessionId":"\(Self.id)"}
                    """
                Anthropic.Code.Transcript.apply([Byte](utf8: line), to: &transcript)
            }
            #expect(transcript.recorded == Time.Instant(secondsSinceUnixEpoch: 1_767_323_045))
        }

        @Test func `a line of another session changes neither title nor folder`() throws {
            var transcript = try Self.transcript()
            let line = """
                {"type":"user","sessionId":"00000000-0000-4000-8000-000000000002","cwd":"/other","agentName":"Other"}
                """
            Anthropic.Code.Transcript.apply([Byte](utf8: line), to: &transcript)
            #expect(transcript.session.title == "Unnamed")
            #expect(transcript.session.directory == nil)
        }
    }
#endif
