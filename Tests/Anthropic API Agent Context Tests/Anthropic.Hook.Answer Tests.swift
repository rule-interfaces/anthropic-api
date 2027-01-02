#if Agent
    import Agent
    import Agent_Context
    import Anthropic_API_Agent_Context
    import Anthropic_API_Hook
    import Logic
    import Testing

    @Suite struct `Anthropic.Hook.Answer Tests` {
        static func fit(_ text: String, _ delivery: Agent.Context.Delivery) -> Agent.Context.Fit {
            let entry = Agent.Context.Entry(
                id: Agent.Context.Entry.ID(rawValue: text),
                version: Agent.Context.Entry.Version(rawValue: "1"),
                text: text,
                condition: .always,
                delivery: delivery
            )
            return Agent.Context.Fit(
                entry: entry,
                reasons: [Agent.Context.Reason(place: Agent.Context.Place(complete: []), facts: [])]
            )
        }

        static func selection(_ fits: [Agent.Context.Fit]) -> Agent.Context.Selection {
            Agent.Context.Selection(fits: fits, received: [], omitted: [])
        }

        @Test
        func `held texts refuse the call and the others stand beside it`() throws {
            let selection = Self.selection([Self.fit("a", .hold), Self.fit("b", .each), Self.fit("c", .hold)])
            let answer = try Anthropic.Hook.Answer(selection, to: recorded("PreToolUse.Bash").event)
            #expect(
                answer.description
                    == #"{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"a\n\nc","additionalContext":"b"}}"#
            )
        }

        @Test
        func `a call with nothing held gets no decision`() throws {
            let selection = Self.selection([Self.fit("b", .each)])
            let answer = try Anthropic.Hook.Answer(selection, to: recorded("PreToolUse.Bash").event)
            #expect(
                answer.description
                    == #"{"hookSpecificOutput":{"hookEventName":"PreToolUse","additionalContext":"b"}}"#
            )
        }

        @Test(
            arguments: [
                ("SessionStart.startup", "SessionStart", Agent.Context.Delivery.start),
                ("SubagentStart", "SubagentStart", .start),
                ("PostToolUse.Edit", "PostToolUse", .after),
                ("PostToolBatch.Edit.Write", "PostToolBatch", .after),
            ]
        )
        func `a selection at a recorded event is context under that event's name`(
            name: String,
            event: String,
            delivery: Agent.Context.Delivery
        ) throws {
            let selection = Self.selection([Self.fit("a", delivery), Self.fit("b", delivery)])
            let answer = try Anthropic.Hook.Answer(selection, to: recorded(name).event)
            #expect(
                answer.description
                    == #"{"hookSpecificOutput":{"hookEventName":"\#(event)","additionalContext":"a\n\nb"}}"#
            )
        }

        @Test
        func `a selection before a summary is printed as plain text`() throws {
            let selection = Self.selection([Self.fit("a", .summary), Self.fit("b", .summary)])
            let answer = try Anthropic.Hook.Answer(selection, to: recorded("PreCompact").event)
            #expect(answer == .text("a\n\nb"))
            #expect(answer.description == "a\n\nb")
        }

        @Test(
            arguments: [
                ("SessionStart.startup", "{}"),
                ("SubagentStart", "{}"),
                ("PreToolUse.Bash", "{}"),
                ("PostToolUse.Edit", "{}"),
                ("PostToolBatch.Edit.Write", "{}"),
                ("PreCompact", ""),
            ]
        )
        func `an empty selection adds nothing`(name: String, text: String) throws {
            let answer = try Anthropic.Hook.Answer(Self.selection([]), to: recorded(name).event)
            #expect(answer.description == text)
        }

        @Test
        func `the caller writes the text of a fit`() throws {
            let answer = try Anthropic.Hook.Answer(
                Self.selection([Self.fit("a", .summary)]),
                to: recorded("PreCompact").event,
                text: { "1: " + $0.entry.text }
            )
            #expect(answer == .text("1: a"))
        }

        @Test(arguments: ["SessionStart.startup", "PreToolUse.Bash", "PreCompact"])
        func `context to the limit is printed and context over it is refused`(name: String) throws {
            let event = try recorded(name).event
            let whole = Self.selection([Self.fit(String(repeating: "\u{1F600}", count: 5000), .each)])
            let over = Self.selection([Self.fit(String(repeating: "\u{1F600}", count: 5000) + "a", .each)])
            #expect(throws: Never.self) { try Anthropic.Hook.Answer(whole, to: event) }
            #expect(throws: Anthropic.Hook.Answer.Error.length(10_001)) { try Anthropic.Hook.Answer(over, to: event) }
        }

        @Test
        func `a refusal is not bound by the limit of context`() throws {
            let text = String(repeating: "a", count: 28_000)
            let answer = try Anthropic.Hook.Answer(
                Self.selection([Self.fit(text, .hold)]),
                to: recorded("PreToolUse.Bash").event
            )
            #expect(answer == .output(.init(specific: .preToolUse(.init(.deny, reason: text)))))
        }

        @Test(arguments: ["Stop", "SubagentStop"])
        func `an event that takes no context is refused`(name: String) throws {
            let event = try recorded(name).event
            #expect(throws: Anthropic.Hook.Answer.Error.event(event.name)) {
                try Anthropic.Hook.Answer(Self.selection([]), to: event)
            }
        }
    }
#endif
