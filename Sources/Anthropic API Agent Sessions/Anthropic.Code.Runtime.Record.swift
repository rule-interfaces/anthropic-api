#if Agent
    import Anthropic_API

    extension Anthropic.Code.Runtime {
        struct Record: Decodable {
            var sessionId: Swift.String
            var pid: Swift.Int64
            var name: Swift.String
            var cwd: Swift.String?
            var status: Swift.String?
            var statusUpdatedAt: Stamp?
            var updatedAt: Stamp?
        }
    }
#endif
