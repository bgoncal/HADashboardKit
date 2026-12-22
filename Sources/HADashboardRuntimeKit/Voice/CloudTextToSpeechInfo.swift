import Foundation

/// The languages and voices of Cloud's text-to-speech (`CloudTTSInfo`, `cloud/tts/info`).
public struct CloudTextToSpeechInfo: Equatable, Sendable {
    /// Every voice, in the server's order.
    public var voices: [CloudTextToSpeechVoice]

    public init(voices: [CloudTextToSpeechVoice] = []) {
        self.voices = voices
    }

    /// From the answer's `languages`: triples of language, voice id and voice name.
    public init(value: HADashboardValue) {
        self.init(voices: (value["languages"]?.arrayValue ?? []).compactMap { triple in
            let parts = triple.arrayValue?.compactMap(\.stringValue) ?? []
            return parts.count >= 3 ? CloudTextToSpeechVoice(language: parts[0], id: parts[1], name: parts[2]) : nil
        })
    }

    /// The languages, each once, in the order they first come (`getCloudTtsLanguages`).
    public var languages: [String] {
        var seen = Set<String>()
        return voices.map(\.language).filter { seen.insert($0).inserted }
    }

    /// The voices that speak a language (`getCloudTtsSupportedVoices`).
    public func voices(for language: String) -> [CloudTextToSpeechVoice] {
        voices.filter { $0.language == language }
    }

    /// The voice to save with a new language (`_handleLanguageChange`): the one in use when it
    /// speaks that language too, else the language's first. `nil` for a language with no voice.
    public func voice(for language: String, keeping current: String?) -> CloudVoice? {
        let offered = voices(for: language)
        guard let voice = offered.first(where: { $0.id == current }) ?? offered.first else {
            return nil
        }
        return CloudVoice(language: language, voice: voice.id)
    }
}
