import Foundation

/// How a CSS gradient runs over the page.
public enum ThemeGradientDirection: Equatable, Hashable, Sendable {
    /// Degrees clockwise from upwards.
    case angle(Double)
    /// Towards a corner, given as its position.
    case corner(ThemeBackgroundPosition)
    case circle(center: ThemeBackgroundPosition)
    case ellipse(center: ThemeBackgroundPosition)
}
