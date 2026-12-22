import Foundation

/// A message on a topic (`MQTTMessage`), with when it was logged where the server says
/// (`MQTTLoggedMessage`).
public struct MQTTMessage: Equatable, Sendable {
    public var topic: String
    public var payload: String
    public var qos: Int
    public var retain: Bool
    /// When the server logged it, as it writes it; `nil` for a message just heard.
    public var time: String?

    public init(topic: String, payload: String, qos: Int = 0, retain: Bool = false, time: String? = nil) {
        self.topic = topic
        self.payload = payload
        self.qos = qos
        self.retain = retain
        self.time = time
    }

    public init(value: HADashboardValue) {
        self.init(
            topic: value["topic"]?.stringValue ?? "",
            payload: value["payload"]?.stringValue ?? value["payload"].map(Self.json) ?? "",
            qos: value["qos"]?.intValue ?? 0,
            retain: value["retain"]?.boolValue ?? false,
            time: value["time"]?.stringValue
        )
    }

    /// The payload as the listening card shows it when it formats JSON
    /// (`JSON.stringify(JSON.parse(payload), null, 4)`): indented by four spaces when it is JSON,
    /// as it came otherwise.
    public var formattedPayload: String {
        guard let data = payload.data(using: .utf8),
              (try? JSONSerialization.jsonObject(with: data, options: [.fragmentsAllowed])) != nil else {
            return payload
        }
        return Self.indented(payload)
    }

    /// A JSON text laid out again with an indent of four spaces, its numbers and strings left as
    /// they were written.
    static func indented(_ json: String) -> String {
        var result = ""
        var depth = 0
        var isInString = false
        var isEscaped = false
        /// Whether the last thing written opened an object or an array.
        var hasJustOpened = false
        func newLine() {
            result += "\n" + String(repeating: " ", count: depth * 4)
        }
        for character in json {
            if isInString {
                result.append(character)
                if isEscaped {
                    isEscaped = false
                } else if character == "\\" {
                    isEscaped = true
                } else if character == "\"" {
                    isInString = false
                }
                continue
            }
            if character.isWhitespace {
                continue
            }
            if character == "}" || character == "]" {
                depth -= 1
                // An empty object or array stays closed on its line.
                if !hasJustOpened {
                    newLine()
                }
                result.append(character)
                hasJustOpened = false
                continue
            }
            if hasJustOpened {
                newLine()
                hasJustOpened = false
            }
            switch character {
            case "{", "[":
                result.append(character)
                depth += 1
                hasJustOpened = true
            case ",":
                result.append(character)
                newLine()
            case ":":
                result += ": "
            case "\"":
                isInString = true
                result.append(character)
            default:
                result.append(character)
            }
        }
        return result
    }

    /// A value written as JSON, for a payload the server sends as an object.
    static func json(_ value: HADashboardValue) -> String {
        guard let data = try? JSONSerialization.data(
            withJSONObject: value.anyValue,
            options: [.prettyPrinted, .sortedKeys, .fragmentsAllowed, .withoutEscapingSlashes]
        ) else {
            return ""
        }
        return String(data: data, encoding: .utf8) ?? ""
    }

    /// The messages the listening card keeps (`_handleMessage`): the newest first, thirty at most
    /// before it.
    public static func keeping(_ message: MQTTMessage, before messages: [MQTTMessage]) -> [MQTTMessage] {
        [message] + (messages.count > 30 ? Array(messages.prefix(29)) : messages)
    }
}
