import Foundation

/// A voice of a text-to-speech engine (`TTSVoice`, `tts/engine/voices`).
public struct TextToSpeechVoice: Identifiable, Equatable, Sendable {
    public var id: String
    public var name: String

    public init(id: String, name: String) {
        self.id = id
        self.name = name
    }

    /// The voices of a `tts/engine/voices` answer; `nil` for an engine that has none to choose.
    public static func list(from value: HADashboardValue) -> [TextToSpeechVoice]? {
        value["voices"]?.arrayValue.map { voices in
            voices.compactMap { voice in
                voice["voice_id"]?.stringValue.map {
                    TextToSpeechVoice(id: $0, name: voice["name"]?.stringValue ?? $0)
                }
            }
        }
    }
}
