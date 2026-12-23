import HADashboardKit

/// A card or a badge the picker suggests for an entity, drawn as it would be added.
public struct DashboardCardSuggestion: Identifiable, Equatable, Sendable {
    public let config: [String: HADashboardValue]
    /// What sets it apart from the other suggestions of the same card, `nil` for the plain one.
    public let label: String?
    /// Whether it is a card or a badge.
    public var kind = DashboardConfigFormKind.card

    /// Two suggestions of one entity differ in their card or in what sets them apart.
    public var id: String {
        [config["type"]?.stringValue, label].compactMap { $0 }.joined(separator: "|")
    }

    /// What the card is called with what sets it apart.
    public func title(words: DashboardFrontendWords) -> String {
        let type = config["type"]?.stringValue ?? ""
        if kind == .badge {
            let name = DashboardBadgeCatalog.name(ofType: type, words: words)
            return label.map { "\(name) - \($0)" } ?? name
        }
        let name = words.text("card.\(type).name")
        return label.map { "\(name) (\($0))" } ?? name
    }
}
