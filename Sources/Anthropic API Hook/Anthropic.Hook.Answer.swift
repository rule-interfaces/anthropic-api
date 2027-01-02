extension Anthropic.Hook {
    @frozen public enum Answer: Hashable {
        case output(Anthropic.Hook.Output)
        case text(Swift.String)
    }
}

extension Anthropic.Hook.Answer: CustomStringConvertible {
    public var description: Swift.String {
        switch self {
        case .output(let output): output.json.serialize()
        case .text(let text): text
        }
    }
}
