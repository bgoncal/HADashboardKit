import Foundation

/// The colours of the frontend's palette a label can be given by name (`THEME_COLORS`), in the
/// order its colour picker lists them. A colour written any other way is `unknown`.
public enum RegistriesThemeColor: String, CaseIterable, Sendable {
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

    /// The colours the picker offers.
    public static let palette = allCases.filter { $0 != .unknown }

    /// The colour's name in English (`ui.components.color-picker.colors.*`).
    public var englishName: String {
        switch self {
        case .primary: "Primary"
        case .accent: "Accent"
        case .red: "Red"
        case .pink: "Pink"
        case .purple: "Purple"
        case .deepPurple: "Deep purple"
        case .indigo: "Indigo"
        case .blue: "Blue"
        case .lightBlue: "Light blue"
        case .cyan: "Cyan"
        case .teal: "Teal"
        case .green: "Green"
        case .lightGreen: "Light green"
        case .lime: "Lime"
        case .yellow: "Yellow"
        case .amber: "Amber"
        case .orange: "Orange"
        case .deepOrange: "Deep orange"
        case .brown: "Brown"
        case .lightGrey: "Light grey"
        case .grey: "Grey"
        case .darkGrey: "Dark grey"
        case .blueGrey: "Blue grey"
        case .black: "Black"
        case .white: "White"
        case .unknown: ""
        }
    }
}
