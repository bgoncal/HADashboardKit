import Foundation

/// A ready-made way of writing a date: the frontend's `ClockCardDatePreset`.
public enum HADashboardDatePreset: String, Equatable, Sendable, CaseIterable {
    case short
    case medium
    case long
    case full
    case iso
    /// A value this version of the package does not know.
    case unknown
}
