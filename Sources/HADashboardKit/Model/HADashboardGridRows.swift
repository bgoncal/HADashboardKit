import Foundation

/// How tall a card is in a section's grid: `grid_options.rows`.
public enum HADashboardGridRows: Equatable, Sendable {
    /// A number of 56pt rows.
    case count(Int)
    /// As tall as the card's content.
    case auto

    init?(value: HADashboardValue?) {
        if let count = value?.intValue {
            self = .count(count)
        } else if value?.stringValue == "auto" {
            self = .auto
        } else {
            return nil
        }
    }
}
