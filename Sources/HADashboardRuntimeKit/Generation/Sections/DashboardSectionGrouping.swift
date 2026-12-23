import Foundation

/// How an automatic section of entities is parted (`ENTITIES_SECTION_GROUPS`).
public enum DashboardSectionGrouping: String, CaseIterable, Sendable {
    case none
    case area
    case floor
    case type
    /// One a newer Home Assistant has.
    case unknown

    public static let offered: [DashboardSectionGrouping] = [.none, .area, .floor, .type]
}
