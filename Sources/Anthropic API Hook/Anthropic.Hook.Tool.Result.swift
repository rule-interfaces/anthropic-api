extension Anthropic.Hook.Tool {
    @frozen public struct Result: Hashable {
        public var call: Call
        public var response: JSON

        public init(call: Call, response: JSON) {
            self.call = call
            self.response = response
        }
    }
}

extension Anthropic.Hook.Tool.Result {
    init(members: JSON) throws(Anthropic.Hook.Input.Error) {
        guard let response = members.dictionary?["tool_response"] else { throw .missing("tool_response") }
        self.init(call: try Anthropic.Hook.Tool.Call(members: members), response: response)
    }
}
