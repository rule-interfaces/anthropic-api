#if Agent
    import Agent
    import Agent_Context
    import Anthropic_API_Agent_Context
    import Anthropic_API_Hook
    import Testing

    @Suite struct `Anthropic.Hook.Input Tests` {
        static let session = "00000000-0000-4000-8000-000000000001"

        @Test(arguments: ["SessionStart.startup", "PreToolUse.Write", "PostToolBatch.Edit.Write", "PreCompact"])
        func `a recorded event of the session itself has the session as recipient`(name: String) throws {
            let session = try #require(Agent.Session.ID(Self.session))
            #expect(try recorded(name).recipient == Agent.Context.Recipient(session: session, subagent: nil))
        }

        @Test(arguments: ["SubagentStart", "PreToolUse.Read.Subagent"])
        func `a recorded start and a recorded call of one subagent have the same recipient`(name: String) throws {
            let session = try #require(Agent.Session.ID(Self.session))
            let subagent = Agent.Context.Recipient.Subagent(rawValue: "a0000000000000001")
            #expect(try recorded(name).recipient == Agent.Context.Recipient(session: session, subagent: subagent))
        }

        @Test(arguments: [#"{"hook_event_name": "Stop"}"#, #"{"hook_event_name": "Stop", "session_id": "abc123"}"#])
        func `a payload without a session that is a UUID has no recipient`(text: String) throws {
            #expect(try Anthropic.Hook.Input(text).recipient == nil)
        }
    }
#endif
