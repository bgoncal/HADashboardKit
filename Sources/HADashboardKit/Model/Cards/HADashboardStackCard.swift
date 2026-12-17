import Foundation

/// Cards laid out together: the frontend's `vertical-stack`, `horizontal-stack` and `grid` cards.
public struct HADashboardStackCard: Equatable, Sendable {
    public let title: String?
    public let cards: [HADashboardCard]
    /// How many columns a `grid` card has. The frontend's default is three.
    public let columns: Int
    public let isSquare: Bool?

    public init(value: HADashboardValue) {
        self.title = value["title"]?.stringValue
        self.cards = HADashboardCard.list(from: value["cards"])
        self.columns = max(1, value["columns"]?.intValue ?? 3)
        self.isSquare = value["square"]?.boolValue
    }
}
