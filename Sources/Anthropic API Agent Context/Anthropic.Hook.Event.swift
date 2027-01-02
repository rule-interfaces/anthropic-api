#if Agent
    public import Agent
    public import Agent_Context
    public import Anthropic_API_Hook

    extension Anthropic.Hook.Event {
        public var moment: Agent.Context.Moment? {
            switch self {
            case .sessionStart: .session
            case .subagentStart: .subagent
            case .preToolUse: .call
            case .postToolUse, .postToolBatch: .result
            case .preCompact: .summary
            case .postCompact, .other: nil
            }
        }
    }
#endif
