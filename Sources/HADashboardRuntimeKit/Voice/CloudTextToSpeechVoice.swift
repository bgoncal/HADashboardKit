import Foundation

/// A voice of Cloud's text-to-speech, with the language it speaks (a triple of `CloudTTSInfo.languages`).
public struct CloudTextToSpeechVoice: Identifiable, Equatable, Sendable {
    public var language: String
    public var id: String
    public var name: String

    public init(language: String, id: String, name: String) {
        self.language = language
        self.id = id
        self.name = name
    }
}
