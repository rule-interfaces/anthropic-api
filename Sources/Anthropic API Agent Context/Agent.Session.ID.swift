#if Agent
    public import Agent
    public import Anthropic_API_Hook

    extension Agent.Session.ID {
        public init?(_ id: Anthropic.Hook.Session.ID) {
            self.init(id.rawValue)
        }
    }
#endif
