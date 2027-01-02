#if Agent
    import Agent
    import Agent_Context
    import Anthropic_API_Agent_Context
    import Anthropic_API_Hook
    import Testing

    @Suite struct `Anthropic.Hook.Event Tests` {
        @Test(
            arguments: [
                ("SessionStart.startup", Agent.Context.Moment.session),
                ("SessionStart.resume", .session),
                ("SessionStart.compact", .session),
                ("SubagentStart", .subagent),
                ("PreToolUse.Bash", .call),
                ("PreToolUse.Read.Subagent", .call),
                ("PostToolUse.Edit", .result),
                ("PostToolBatch.Edit.Write", .result),
                ("PreCompact", .summary),
                ("PreCompact.instructions", .summary),
            ]
        )
        func `a recorded event is a moment`(name: String, moment: Agent.Context.Moment) throws {
            #expect(try recorded(name).event.moment == moment)
        }

        @Test(arguments: ["Stop", "SubagentStop"])
        func `a recorded event that takes no context is no moment`(name: String) throws {
            #expect(try recorded(name).event.moment == nil)
        }

        @Test
        func `a finished compaction is no moment`() {
            #expect(Anthropic.Hook.Event.postCompact(.init(trigger: .auto)).moment == nil)
        }
    }
#endif
