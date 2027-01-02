#if Agent
    public import Anthropic_API_Hook
    public import Cardinal

    extension Anthropic.Hook.Answer {
        public enum Error: Swift.Error, Hashable {
            case event(Anthropic.Hook.Event.Name)
            case length(Cardinal)
        }
    }
#endif
