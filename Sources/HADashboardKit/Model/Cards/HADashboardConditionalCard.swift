import Foundation

/// A card shown only while conditions hold: the frontend's `ConditionalCardConfig`.
public struct HADashboardConditionalCard: Equatable, Sendable {
    public let conditions: [HADashboardCondition]
    public let card: HADashboardCard

    public init?(value: HADashboardValue) {
        guard let card = value["card"] else {
            return nil
        }
        self.conditions = HADashboardCondition.list(from: value["conditions"])
        self.card = HADashboardCard(value: card, index: 0)
    }
}
