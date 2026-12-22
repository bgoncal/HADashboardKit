import Foundation

/// A wake word a streaming wake word engine knows (`WakeWord`, `wake_word/info`).
public struct WakeWord: Identifiable, Equatable, Sendable {
    public var id: String
    public var name: String
    public var phrase: String?

    public init(id: String, name: String, phrase: String? = nil) {
        self.id = id
        self.name = name
        self.phrase = phrase
    }

    /// The wake words of a `wake_word/info` answer.
    public static func list(from value: HADashboardValue) -> [WakeWord] {
        (value["wake_words"]?.arrayValue ?? []).compactMap { word in
            word["id"]?.stringValue.map {
                WakeWord(id: $0, name: word["name"]?.stringValue ?? $0, phrase: word["phrase"]?.stringValue)
            }
        }
    }
}
