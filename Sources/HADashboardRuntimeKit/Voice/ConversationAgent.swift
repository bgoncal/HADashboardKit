import Foundation

/// An agent that understands what is said to Assist (`Agent`, `conversation/agent/list`).
public struct ConversationAgent: Identifiable, Equatable, Sendable {
    /// Home Assistant's own agent, which handles commands locally.
    public static let homeAssistantId = "conversation.home_assistant"

    public var id: String
    public var name: String
    public var supportedLanguages: ConversationLanguages

    public init(id: String, name: String, supportedLanguages: ConversationLanguages) {
        self.id = id
        self.name = name
        self.supportedLanguages = supportedLanguages
    }

    public init?(value: HADashboardValue) {
        guard let id = value["id"]?.stringValue else {
            return nil
        }
        let languages: ConversationLanguages = value["supported_languages"]?.arrayValue
            .map { .list($0.compactMap(\.stringValue)) } ?? .all
        self.init(id: id, name: value["name"]?.stringValue ?? id, supportedLanguages: languages)
    }

    /// The agents of a `conversation/agent/list` answer.
    public static func list(from value: HADashboardValue) -> [ConversationAgent] {
        (value["agents"]?.arrayValue ?? []).compactMap(ConversationAgent.init(value:))
    }

    /// Whether it can be chosen: one that takes no language is listed but disabled.
    public var isSelectable: Bool {
        supportedLanguages != .list([])
    }

    public func supports(_ language: String?) -> Bool {
        guard let language, !language.isEmpty else {
            return true
        }
        switch supportedLanguages {
        case .all: return true
        case let .list(languages): return languages.contains(language)
        }
    }

    /// The agent the picker chooses when none is: Home Assistant's own when it speaks the
    /// language, else the first that does.
    public static func defaultAgent(among agents: [ConversationAgent], language: String?) -> ConversationAgent? {
        agents.first { $0.id == homeAssistantId && $0.supports(language) } ?? agents.first { $0.supports(language) }
    }
}
