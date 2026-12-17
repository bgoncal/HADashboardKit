import Foundation

/// Whether something is drawn light, dark or as the interface is: the frontend's `ThemeMode`.
public enum HADashboardThemeMode: String, Equatable, Sendable, CaseIterable {
    case auto
    case light
    case dark
    /// A value this version of the package does not know.
    case unknown
}
