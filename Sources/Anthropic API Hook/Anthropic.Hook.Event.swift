extension Anthropic.Hook {
    public enum Event: Hashable {
        case preToolUse(Anthropic.Hook.Tool.Call)
        case postToolUse(Anthropic.Hook.Tool.Call, response: JSON)
        case postToolBatch([Anthropic.Hook.Tool.Result])
        case sessionStart(Anthropic.Hook.Session.Source)
        case subagentStart(Anthropic.Hook.Agent)
        case preCompact(Anthropic.Hook.Compaction.Trigger, instructions: Swift.String?)
        case postCompact(Anthropic.Hook.Compaction)
        case other(Name)
    }
}

extension Anthropic.Hook.Event {
    public var name: Name {
        switch self {
        case .preToolUse: .preToolUse
        case .postToolUse: .postToolUse
        case .postToolBatch: .postToolBatch
        case .sessionStart: .sessionStart
        case .subagentStart: .subagentStart
        case .preCompact: .preCompact
        case .postCompact: .postCompact
        case .other(let name): name
        }
    }

    public var calls: [Anthropic.Hook.Tool.Call] {
        switch self {
        case .preToolUse(let call), .postToolUse(let call, _): [call]
        case .postToolBatch(let results): results.map(\.call)
        case .sessionStart, .subagentStart, .preCompact, .postCompact, .other: []
        }
    }
}

extension Anthropic.Hook.Event {
    init(members: JSON) throws(Anthropic.Hook.Input.Error) {
        guard let name = Swift.String(members["hook_event_name"] as JSON?) else {
            throw .missing("hook_event_name")
        }
        switch Name(rawValue: name) {
        case .preToolUse:
            self = .preToolUse(try Anthropic.Hook.Tool.Call(members: members))

        case .postToolUse:
            guard let response = members.dictionary?["tool_response"] else { throw .missing("tool_response") }
            self = .postToolUse(try Anthropic.Hook.Tool.Call(members: members), response: response)

        case .postToolBatch:
            guard let calls = members["tool_calls"].array else { throw .missing("tool_calls") }
            self = .postToolBatch(
                try calls.map { call throws(Anthropic.Hook.Input.Error) in
                    try Anthropic.Hook.Tool.Result(members: call)
                }
            )

        case .sessionStart:
            guard let source = Swift.String(members["source"] as JSON?) else { throw .missing("source") }
            self = .sessionStart(Anthropic.Hook.Session.Source(rawValue: source))

        case .subagentStart:
            guard let id = Swift.String(members["agent_id"] as JSON?) else { throw .missing("agent_id") }
            guard let kind = Swift.String(members["agent_type"] as JSON?) else { throw .missing("agent_type") }
            self = .subagentStart(Anthropic.Hook.Agent(id: .init(rawValue: id), kind: .init(rawValue: kind)))

        case .preCompact:
            guard let trigger = Swift.String(members["trigger"] as JSON?) else { throw .missing("trigger") }
            self = .preCompact(
                Anthropic.Hook.Compaction.Trigger(rawValue: trigger),
                instructions: Swift.String(members["custom_instructions"] as JSON?)
            )

        case .postCompact:
            guard let trigger = Swift.String(members["trigger"] as JSON?) else { throw .missing("trigger") }
            self = .postCompact(
                Anthropic.Hook.Compaction(
                    trigger: Anthropic.Hook.Compaction.Trigger(rawValue: trigger),
                    summary: Swift.String(members["compact_summary"] as JSON?)
                )
            )

        case let other:
            self = .other(other)
        }
    }
}

extension Anthropic.Hook.Event: Swift.Sendable {}
