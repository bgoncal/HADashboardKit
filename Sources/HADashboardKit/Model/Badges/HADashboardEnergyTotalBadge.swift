import Foundation

/// The `power-total`, `water-total` and `gas-total` badges: what the home uses now. The
/// frontend's `PowerTotalBadgeConfig` and its siblings.
public struct HADashboardEnergyTotalBadge: Equatable, Sendable {
    public let kind: HADashboardEnergyTotalKind
    public let title: String?
    /// Which energy period selection the badge follows, on a dashboard with several.
    public let collectionKey: String?

    init?(type: String, value: HADashboardValue) {
        guard let kind = HADashboardEnergyTotalKind(rawValue: type), kind != .unknown else {
            return nil
        }
        self.kind = kind
        self.title = value["title"]?.stringValue
        self.collectionKey = value["collection_key"]?.stringValue
    }
}
