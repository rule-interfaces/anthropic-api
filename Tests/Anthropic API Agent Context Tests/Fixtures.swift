#if Agent
    import Anthropic_API_Hook
    import Foundation

    func recorded(_ name: String) throws -> Anthropic.Hook.Input {
        let folder = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        return try Anthropic.Hook.Input(
            String(contentsOf: folder.appendingPathComponent("Fixtures/Hook/\(name).json"), encoding: .utf8)
        )
    }
#endif
