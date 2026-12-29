#if Agent
    public import Agent
    public import Anthropic_API
    public import Byte
    import JSON
    import JSON_Standard_Library_Integration

    extension Anthropic.Code {
        public enum Runtime {}
    }

    extension Anthropic.Code.Runtime {
        public static func folder(in home: File.Directory) -> File.Directory {
            File.Directory(home.path / ".claude" / "sessions")
        }

        public static let basis = "Explicit Claude runtime metadata"

        public static func session<Bytes: Swift.Collection<Byte>>(_ bytes: Bytes, at now: Time.Instant) -> Agent.Session? {
            let record: Record
            do throws(DecodingError) {
                record = try JSON.decode(Record.self, from: bytes)
            } catch {
                return nil
            }
            guard let id = Agent.Session.ID(record.sessionId),
                let number = Swift.Int32(exactly: record.pid), number > 1,
                let updated = [record.statusUpdatedAt, record.updatedAt].compactMap({ $0?.instant }).max()
            else { return nil }
            let state: Agent.Session.State
            switch record.status {
            case "busy", "working": state = .working
            case "idle": state = .idle
            case "waiting_for_input", "waiting_for_approval": state = .waitingForUser
            case "paused", "rate_limited": state = .paused
            default: state = .unknown
            }
            return Agent.Session(
                id: id,
                provider: Anthropic.Code.provider,
                title: Agent.Session.title(cleaning: record.name),
                directory: Agent.Session.directory(record.cwd),
                state: state,
                updated: updated,
                process: Kernel.Process.ID(rawValue: number),
                basis: basis
            )
            .fresh(at: now)
        }
    }
#endif
