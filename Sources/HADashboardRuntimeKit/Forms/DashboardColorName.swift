import Foundation

/// The colors the frontend's color picker offers, in its order: its `THEME_COLORS`.
public enum DashboardColorName: String, CaseIterable, Sendable {
    case primary
    case accent
    case red
    case pink
    case purple
    case deepPurple = "deep-purple"
    case indigo
    case blue
    case lightBlue = "light-blue"
    case cyan
    case teal
    case green
    case lightGreen = "light-green"
    case lime
    case yellow
    case amber
    case orange
    case deepOrange = "deep-orange"
    case brown
    case lightGrey = "light-grey"
    case grey
    case darkGrey = "dark-grey"
    case blueGrey = "blue-grey"
    case black
    case white
    case unknown
}
