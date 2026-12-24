import Foundation

/// The modes a theme can be drawn in (`ThemeModeSupport` of the frontend).
public enum ThemeModeSupport: String, CaseIterable, Equatable, Sendable {
    case both
    case light
    case dark
    /// The theme has no modes: its colours are the same whatever the mode, over the light ones.
    case fixed = "none"
}
