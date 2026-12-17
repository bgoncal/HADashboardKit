import Foundation

/// Markdown text: the frontend's `MarkdownCardConfig`.
public struct HADashboardMarkdownCard: Equatable, Sendable {
    /// The Markdown. It may hold a template; `{{ user }}` is the only one the home dashboard uses.
    public let content: String
    public let title: String?
    /// Draws the text alone, without a card around it.
    public let isTextOnly: Bool
    public let cardSize: Int?
    /// The entities whose changes redraw the card, when its template does not name them.
    public let entityIds: [String]?
    /// The theme the card is drawn in, in place of the dashboard's.
    public let theme: String?
    public let showsEmpty: Bool?
    public let tapAction: HADashboardAction?
    public let holdAction: HADashboardAction?
    public let doubleTapAction: HADashboardAction?

    public init(value: HADashboardValue) {
        self.content = value["content"]?.stringValue ?? ""
        self.title = value["title"]?.stringValue
        self.isTextOnly = value["text_only"]?.boolValue ?? false
        self.cardSize = value["card_size"]?.intValue
        self.entityIds = value["entity_ids"]?.stringArrayValue
        self.theme = value["theme"]?.stringValue
        self.showsEmpty = value["show_empty"]?.boolValue
        self.tapAction = HADashboardAction(value: value["tap_action"])
        self.holdAction = HADashboardAction(value: value["hold_action"])
        self.doubleTapAction = HADashboardAction(value: value["double_tap_action"])
    }
}
