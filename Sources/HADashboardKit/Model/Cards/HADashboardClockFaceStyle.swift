import Foundation

/// What `face_style` of `ClockCardConfig` can be.
public enum HADashboardClockFaceStyle: String, Equatable, Sendable, CaseIterable {
    case markers
    case numbersUpright = "numbers_upright"
    case roman
    /// A value this version of the package does not know.
    case unknown
}
