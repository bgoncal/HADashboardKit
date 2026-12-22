import Foundation

/// An engine that turns speech into text or text into speech (`STTEngine`, `TTSEngine`).
public struct SpeechEngine: Identifiable, Equatable, Sendable {
    /// An entity id, or an integration's name for an engine of the old kind.
    public var id: String
    public var name: String?
    public var supportedLanguages: [String]
    /// A text-to-speech engine the server is about to drop, offered only while it is the one chosen.
    public var isDeprecated: Bool

    public init(id: String, name: String? = nil, supportedLanguages: [String] = [], isDeprecated: Bool = false) {
        self.id = id
        self.name = name
        self.supportedLanguages = supportedLanguages
        self.isDeprecated = isDeprecated
    }

    public init?(value: HADashboardValue) {
        guard let id = value["engine_id"]?.stringValue else {
            return nil
        }
        self.init(
            id: id,
            name: value["name"]?.stringValue,
            supportedLanguages: (value["supported_languages"]?.arrayValue ?? []).compactMap(\.stringValue),
            isDeprecated: value["deprecated"]?.boolValue ?? false
        )
    }

    /// The engines of a `stt/engine/list` or `tts/engine/list` answer.
    public static func list(from value: HADashboardValue) -> [SpeechEngine] {
        (value["providers"]?.arrayValue ?? []).compactMap(SpeechEngine.init(value:))
    }

    /// Whether it can be chosen: one that speaks none of the pipeline's languages is listed but
    /// disabled.
    public var isSelectable: Bool {
        !supportedLanguages.isEmpty
    }

    /// Whether the engine is an entity, named by its entity; else by its own name or its id.
    public var isEntity: Bool {
        id.contains(".")
    }

    /// The engines a picker offers: the deprecated ones only while chosen.
    public static func offered(_ engines: [SpeechEngine], selected: String?) -> [SpeechEngine] {
        engines.filter { !$0.isDeprecated || $0.id == selected }
    }
}
