#if Agent
    public import Agent
    public import Anthropic_API

    extension Anthropic {
        public enum Code {}
    }

    extension Anthropic.Code {
        public static let provider = Agent.Session.Provider(rawValue: "claude")

        public static let variables = ["CLAUDE_CODE_SESSION_ID", "CLAUDE_SESSION_ID"]
    }
#endif
