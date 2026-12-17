import Foundation

public extension HADashboardView {
    /// Every card of the view, wherever the view keeps it.
    var allCards: [HADashboardCard] {
        cards + sections.flatMap(\.allCards) + (sidebar?.sections.flatMap(\.allCards) ?? [])
    }

    /// The types of the view's cards that have no model, each once, in order of appearance.
    var unknownCardTypes: [String] {
        var seen = Set<String>()
        return allCards.flatMap(\.unknownTypes).filter { seen.insert($0).inserted }
    }
}
