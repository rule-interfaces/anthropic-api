#if Agent
    import Anthropic_API
    import Byte
    import ISO_8601_1
    import Time

    extension Anthropic.Code {
        static func instant(_ text: Swift.String) -> Time.Instant? {
            do throws(ISO.`8601`.`1`.DateTime.Parser<ArraySlice<Byte>>.Error) {
                return try ISO.`8601`.`1`.DateTime(text).instant
            } catch {
                return nil
            }
        }
    }
#endif
