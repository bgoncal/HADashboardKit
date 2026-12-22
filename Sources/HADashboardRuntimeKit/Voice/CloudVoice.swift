import Foundation

/// A voice of Cloud's text-to-speech, with the language it speaks (`tts_default_voice`, a pair).
public struct CloudVoice: Equatable, Sendable {
    public var language: String
    public var voice: String

    public init(language: String, voice: String) {
        self.language = language
        self.voice = voice
    }

    /// As the server takes it: `[language, voice]`.
    public var value: HADashboardValue {
        [.string(language), .string(voice)]
    }
}
