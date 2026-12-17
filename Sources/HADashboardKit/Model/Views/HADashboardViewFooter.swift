import Foundation

/// What a `sections` view shows under its sections: the frontend's `LovelaceViewFooterConfig`.
public struct HADashboardViewFooter: Equatable, Sendable {
    public let card: HADashboardCard?
    /// How wide the footer's card can get, in points. `nil` is the frontend's 600.
    public let maxWidth: Double?

    /// `DEFAULT_FOOTER_MAX_WIDTH_PX`.
    public static let defaultMaxWidth = 600.0

    init(value: HADashboardValue) {
        self.card = value["card"].map { HADashboardCard(value: $0, index: 0) }
        self.maxWidth = value["max_width"]?.doubleValue
    }
}
