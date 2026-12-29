#if Agent
    import Agent
    import Anthropic_API
    import Anthropic_API_Agent_Sessions
    import Byte
    import Testing

    @Suite struct `Anthropic.Code.Runtime Tests` {
        static let id = "00000000-0000-4000-8000-000000000001"
        static let now = Time.Instant(secondsSinceUnixEpoch: 1_000_000)

        static func session(status: Swift.String, at seconds: Swift.Int64) -> Agent.Session? {
            let record = """
                {"sessionId":"\(id)","pid":42,"name":"Build app","cwd":"/project","status":"\(status)","statusUpdatedAt":\(seconds)}
                """
            return Anthropic.Code.Runtime.session([Byte](utf8: record), at: now)
        }

        @Test func `a live runtime record keeps its state however long it holds`() {
            #expect(Self.session(status: "idle", at: 1_000_000)?.state == .idle)
            #expect(Self.session(status: "waiting_for_approval", at: 999_400)?.state == .waitingForUser)
            #expect(Self.session(status: "paused", at: 1_000_000)?.state == .paused)
            #expect(Self.session(status: "busy", at: 999_811)?.state == .working)
        }

        @Test func `a record names its process, folder and title`() {
            let session = Self.session(status: "busy", at: 1_000_000)
            #expect(session?.process?.description == "42")
            #expect(session?.directory == Agent.Session.directory("/project"))
            #expect(session?.title == "Build app")
            #expect(session?.provider == Anthropic.Code.provider)
        }

        @Test func `a record without the fields of a session is none`() {
            #expect(Anthropic.Code.Runtime.session([Byte](utf8: "{}"), at: Self.now) == nil)
        }
    }
#endif
