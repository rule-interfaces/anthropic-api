import Anthropic_API_Hook
import Testing

@Suite
struct `Anthropic.Hook.Answer Tests` {
    @Test
    func `an output is printed as JSON and a text as it is`() {
        #expect(Anthropic.Hook.Answer.output(.init(message: "held")).description == #"{"systemMessage":"held"}"#)
        #expect(Anthropic.Hook.Answer.text("Keep \"a\"").description == "Keep \"a\"")
    }
}
