#if Agent
    import Anthropic_API
    import Byte
    import ISO_8601_1
    import Time

    extension Anthropic.Code.Runtime {
        enum Stamp: Decodable {
            case text(Swift.String)
            case number(Swift.Double)

            init(from decoder: any Decoder) throws {
                let container = try decoder.singleValueContainer()
                // swift-linter:disable:next do throws for typed catch
                // REASON: Decodable's containers throw untyped; a stamp that is not text is a number.
                do {
                    self = .text(try container.decode(Swift.String.self))
                } catch {
                    self = .number(try container.decode(Swift.Double.self))
                }
            }
        }
    }

    extension Anthropic.Code.Runtime.Stamp {
        var instant: Time.Instant? {
            switch self {
            case .text(let text):
                do throws(ISO.`8601`.`1`.DateTime.Parser<ArraySlice<Byte>>.Error) {
                    return try ISO.`8601`.`1`.DateTime(text).instant
                } catch {
                    return nil
                }

            case .number(let number):
                let seconds = number > 100_000_000_000 ? number / 1_000 : number
                guard let whole = Swift.Int64(exactly: seconds.rounded(.down)) else { return nil }
                return Time.Instant(secondsSinceUnixEpoch: whole)
            }
        }
    }
#endif
