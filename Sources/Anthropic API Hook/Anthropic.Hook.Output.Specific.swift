extension Anthropic.Hook.Output {
    @frozen public enum Specific: Hashable {
        case preToolUse(Anthropic.Hook.Permission?, context: Swift.String? = nil)
        case postToolUse(context: Swift.String)
        case postToolBatch(context: Swift.String)
        case sessionStart(context: Swift.String)
        case subagentStart(context: Swift.String)
    }
}

extension Anthropic.Hook.Output.Specific {
    public var event: Anthropic.Hook.Event.Name {
        switch self {
        case .preToolUse: .preToolUse
        case .postToolUse: .postToolUse
        case .postToolBatch: .postToolBatch
        case .sessionStart: .sessionStart
        case .subagentStart: .subagentStart
        }
    }

    var json: JSON {
        var members: [(Swift.String, JSON)] = [("hookEventName", .string(event.description))]
        let context: Swift.String?
        switch self {
        case .preToolUse(let permission, let text):
            if let permission {
                members.append(("permissionDecision", .string(permission.decision.rawValue)))
                if let reason = permission.reason {
                    members.append(("permissionDecisionReason", .string(reason)))
                }
            }
            context = text

        case .postToolUse(let text), .postToolBatch(let text), .sessionStart(let text), .subagentStart(let text):
            context = text
        }
        if let context {
            members.append(("additionalContext", .string(context)))
        }
        return .object(members)
    }
}
