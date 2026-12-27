#if Agent
    public import Agent
    public import Anthropic
    public import Byte
    import ISO_8601_1
    import JSON
    import JSON_Standard_Library_Integration

    extension Anthropic.Code {
        public enum Transcript {}
    }

    extension Anthropic.Code.Transcript {
        public static func folder(in home: File.Directory) -> File.Directory {
            File.Directory(home.path / ".claude" / "projects")
        }

        public static let basis = "Transcript metadata; no live runtime record"

        public static func apply<Bytes: Swift.Collection<Byte>>(_ line: Bytes, to transcript: inout Agent.Transcript) {
            let row: Line
            do throws(DecodingError) {
                row = try JSON.decode(Line.self, from: line)
            } catch {
                return
            }
            if let time = row.timestamp.flatMap(Anthropic.Code.instant), transcript.recorded.map({ time > $0 }) ?? true {
                transcript.recorded = time
            }
            guard let id = row.sessionId.flatMap(Agent.Session.ID.init), id == transcript.session.id else { return }
            if let title = row.customTitle ?? row.agentName { transcript.session.title = Agent.Session.title(cleaning: title) }
            if let directory = Agent.Session.directory(row.cwd) { transcript.session.directory = directory }
        }
    }
#endif
