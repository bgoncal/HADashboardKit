import Foundation

/// What the devices table can be grouped by on a phone: the columns it lets group.
public enum DevicesTableGrouping: String, CaseIterable, Sendable {
    case none
    case area
    case integration
    case manufacturer
}
