import Foundation

/// What heads a device's automatic section (`DEVICE_SECTION_HEADINGS`).
public enum DashboardSectionHeading: String, CaseIterable, Sendable {
    case none
    case device
    case area
    /// One a newer Home Assistant has.
    case unknown

    public static let offered: [DashboardSectionHeading] = [.none, .device, .area]
}
