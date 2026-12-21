import Foundation

/// How Assist's own agent understood a sentence (`AssistDebugResult`): the intent it matched and
/// what it filled the intent's slots with, or that nothing matched.
public struct ParsedSentence: Identifiable, Equatable, Sendable {
    public var sentence: String
    /// `nil` when no intent matched.
    public var intent: String?
    /// The slots the sentence filled, by name, with the text the sentence gave each.
    public var slots: [String: String]
    /// The template of the sentence that matched.
    public var template: String?
    /// Whether the sentence matched a sentence of an automation's trigger, a custom sentence, or a
    /// built-in one.
    public var source: String?

    public var id: String {
        sentence
    }

    public init(
        sentence: String,
        intent: String? = nil,
        slots: [String: String] = [:],
        template: String? = nil,
        source: String? = nil
    ) {
        self.sentence = sentence
        self.intent = intent
        self.slots = slots
        self.template = template
        self.source = source
    }

    /// The sentences of a `conversation/agent/homeassistant/debug` answer, each with the sentence
    /// it was asked about, in order.
    public static func results(sentences: [String], value: HADashboardValue) -> [ParsedSentence] {
        let results = value["results"]?.arrayValue ?? []
        return sentences.enumerated().map { index, sentence in
            guard index < results.count, case let .object(object) = results[index] else {
                return ParsedSentence(sentence: sentence)
            }
            let result = HADashboardValue.object(object)
            // What a slot was filled with, as the sentence said it, or its value.
            let details = (result["details"]?.objectValue ?? [:]).compactMapValues { detail in
                detail["text"]?.stringValue ?? detail["value"]?.stringValue
            }
            let slots = details.isEmpty
                ? (result["slots"]?.objectValue ?? [:]).compactMapValues(\.stringValue)
                : details
            return ParsedSentence(
                sentence: sentence,
                intent: result["intent"]?["name"]?.stringValue,
                slots: slots,
                template: result["sentence_template"]?.stringValue,
                source: result["source"]?.stringValue
            )
        }
    }
}
