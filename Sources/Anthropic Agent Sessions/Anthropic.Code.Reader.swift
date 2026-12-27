#if Agent
    public import Agent
    public import Anthropic
    import Byte
    public import File_System
    import Kernel
    public import Time

    extension Anthropic.Code {
        /// Claude Code's sessions under a home folder: its transcripts, and over them its runtime records.
        public struct Reader: Sendable {
            var transcripts: Agent.Transcript.Reader
            let runtimes: File.Directory

            public init(home: File.Directory) {
                self.transcripts = Agent.Transcript.Reader(
                    folder: Anthropic.Code.Transcript.folder(in: home),
                    provider: Anthropic.Code.provider,
                    state: .inactive,
                    basis: Anthropic.Code.Transcript.basis
                ) { line, transcript in
                    Anthropic.Code.Transcript.apply(line, to: &transcript)
                }
                self.runtimes = Anthropic.Code.Runtime.folder(in: home)
            }
        }
    }

    extension Anthropic.Code.Reader {
        public mutating func read(at now: Time.Instant) -> [Agent.Session] {
            var sessions = Dictionary(transcripts.read(at: now).map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
            for bytes in Self.records(in: runtimes) {
                guard let session = Anthropic.Code.Runtime.session(bytes, at: now) else { continue }
                sessions[session.id] = session
            }
            return sessions.values.sorted(by: Agent.Session.precedes)
        }

        /// The bytes of each `.json` file of the folder of at most 64 KiB, links left out.
        static func records(in folder: File.Directory) -> [[Byte]] {
            var records: [[Byte]] = []
            do throws(File.Directory.Walk.Error) {
                try folder.walk.files { file in
                    guard file.path.string.hasSuffix(".json") else { return .continue }
                    do throws(Kernel.File.Stats.Error) {
                        guard let info = try file.stat.existing(links: .unfollowed), info.type != .symbolicLink,
                            info.size.underlying <= 65_536
                        else { return .continue }
                        do throws(File.System.Read.Range.Error) {
                            records.append(try File.System.Read.Range.bytes(at: file.path, from: .init(0), count: info.size))
                        } catch {
                            return .continue
                        }
                    } catch {
                        return .continue
                    }
                    return .continue
                }
            } catch {
                return records
            }
            return records
        }
    }
#endif
