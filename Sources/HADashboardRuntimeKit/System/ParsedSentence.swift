import Foundation

/// How Assist's own agent understood a sentence (`AssistDebugResult`): what it matched, or that
/// nothing did.
public struct ParsedSentence: Equatable, Sendable {
    public var sentence: String
    /// The code of the language the sentence was read in.
    public var language: String
    /// All the agent said about the sentence: the intent, what its slots were filled with, the
    /// template of the sentence that matched and where that came from. `nil` when nothing matched.
    public var result: HADashboardValue?

    public init(sentence: String, language: String, result: HADashboardValue? = nil) {
        self.sentence = sentence
        self.language = language
        self.result = result
    }

    /// The name of the intent that matched.
    public var intent: String? {
        result?["intent"]?["name"]?.stringValue
    }

    /// The sentences of a `conversation/agent/homeassistant/debug` answer, each with the sentence
    /// it was asked about, in order.
    public static func results(sentences: [String], language: String, value: HADashboardValue) -> [ParsedSentence] {
        let results = value["results"]?.arrayValue ?? []
        return sentences.enumerated().map { index, sentence in
            let result = index < results.count ? results[index] : .null
            return ParsedSentence(sentence: sentence, language: language, result: result == .null ? nil : result)
        }
    }

    /// The sentences typed in a field, one a line, without the empty lines.
    public static func sentences(in text: String) -> [String] {
        text.split(separator: "\n").map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
    }

    /// The language the parser opens with: the one chosen last, else the user's when the agent
    /// speaks it, else English.
    public static func language(remembered: String, user: String, supported: [String]) -> String {
        if !remembered.isEmpty {
            return remembered
        }
        let user = user.replacingOccurrences(of: "_", with: "-")
        return supported.contains(user) ? user : "en"
    }
}
