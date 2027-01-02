#if Agent
    public import Agent
    public import Agent_Context
    public import Anthropic_API_Hook

    extension Agent.Context.Recipient.Subagent {
        public init(_ id: Anthropic.Hook.Agent.ID) {
            self.init(rawValue: id.rawValue)
        }
    }
#endif
