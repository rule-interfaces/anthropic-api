#if Agent
    public import Agent
    public import Anthropic_API
    public import File_System

    extension Anthropic.Code {
        public static func sessions<C: _Concurrency::Clock<Duration>>(home: File.Directory, clock: C) -> Agent.Sessions {
            .polling(Reader(home: home), clock: clock) { reader, now in reader.read(at: now) }
        }
    }
#endif
