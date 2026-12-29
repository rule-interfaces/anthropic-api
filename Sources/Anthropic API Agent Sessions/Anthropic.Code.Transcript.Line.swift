#if Agent
    import Anthropic_API

    extension Anthropic.Code.Transcript {
        struct Line: Decodable {
            var type: Swift.String
            var timestamp: Anthropic.Code.Runtime.Stamp?
            var sessionId: Swift.String?
            var customTitle: Swift.String?
            var agentName: Swift.String?
            var cwd: Swift.String?
        }
    }
#endif
