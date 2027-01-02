#if Agent
    public import Agent
    public import Agent_Context
    public import Anthropic_API_Hook

    extension Anthropic.Hook.Input {
        public var recipient: Agent.Context.Recipient? {
            guard let session = session.flatMap(Agent.Session.ID.init) else { return nil }
            return Agent.Context.Recipient(
                session: session,
                subagent: agent?.id.map(Agent.Context.Recipient.Subagent.init)
            )
        }
    }
#endif
