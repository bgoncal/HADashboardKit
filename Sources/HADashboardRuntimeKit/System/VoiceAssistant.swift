import Foundation

/// A voice assistant entities are exposed to, by the id the server keeps exposure under.
public enum VoiceAssistant: String, CaseIterable, Sendable {
    /// Assist, Home Assistant's own.
    case assist = "conversation"
    case alexa = "cloud.alexa"
    case googleAssistant = "cloud.google_assistant"
    case unknown

    /// The name the frontend gives it (`voiceAssistants`), which is a product's and not translated.
    public var name: String {
        switch self {
        case .assist: "Assist"
        case .alexa: "Amazon Alexa"
        case .googleAssistant: "Google Assistant"
        case .unknown: rawValue
        }
    }
}
