import Foundation

/// The `distribution` card: how a total splits between entities, as one segmented bar.
/// `DistributionCardConfig` in the frontend.
public struct HADashboardDistributionCard: Equatable, Sendable {
    public let title: String?
    public let entities: [HADashboardDistributionEntity]
    public let expandsLegend: Bool?

    public init(value: HADashboardValue) {
        self.title = value["title"]?.stringValue
        self.entities = HADashboardDistributionEntity.list(from: value["entities"])
        self.expandsLegend = value["expand_legend"]?.boolValue
    }
}
