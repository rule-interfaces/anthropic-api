#if Agent
    public import Agent
    public import Agent_Context
    public import Anthropic_API_Hook
    import Cardinal

    extension Anthropic.Hook.Answer {
        public init(
            _ selection: Agent.Context.Selection,
            to event: Anthropic.Hook.Event,
            text: (Agent.Context.Fit) -> Swift.String = { $0.entry.text }
        ) throws(Error) {
            let held = event.moment == .call ? selection.fits.filter { $0.entry.delivery == .hold } : []
            let given = event.moment == .call ? selection.fits.filter { $0.entry.delivery != .hold } : selection.fits
            let refusal = held.isEmpty ? nil : held.map(text).joined(separator: "\n\n")
            let context = given.isEmpty ? nil : given.map(text).joined(separator: "\n\n")
            let length = Cardinal(counting: (context ?? "").utf16)
            guard length <= Anthropic.Hook.Output.limit else { throw .length(length) }
            switch event {
            case .preToolUse where refusal != nil || context != nil:
                let permission = refusal.map { Anthropic.Hook.Permission(.deny, reason: $0) }
                self = .output(Anthropic.Hook.Output(specific: .preToolUse(permission, context: context)))

            case .preToolUse:
                self = .output(Anthropic.Hook.Output())

            case .postToolUse:
                self = .output(Anthropic.Hook.Output(specific: context.map { .postToolUse(context: $0) }))

            case .postToolBatch:
                self = .output(Anthropic.Hook.Output(specific: context.map { .postToolBatch(context: $0) }))

            case .sessionStart:
                self = .output(Anthropic.Hook.Output(specific: context.map { .sessionStart(context: $0) }))

            case .subagentStart:
                self = .output(Anthropic.Hook.Output(specific: context.map { .subagentStart(context: $0) }))

            case .preCompact:
                self = .text(context ?? "")

            case .postCompact, .other:
                throw .event(event.name)
            }
        }
    }
#endif
