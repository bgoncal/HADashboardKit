import Foundation

/// What the profile's theme rows offer (`ha-theme-settings`): the themes to pick from, and the
/// mode and colours that can be chosen for the one drawn, with what that theme decides itself.
public struct ProfileThemeOptions: Equatable, Sendable {
    /// The server's themes by name, in alphabetical order whatever their case. The frontend's own
    /// is offered before them, as "Home Assistant".
    public let names: [String]
    /// The theme chosen; `nil` for the server's default.
    public let selection: String?
    /// The theme drawn: the one chosen, or the server's default for the mode the page is in.
    public let drawnTheme: String
    /// Whether a mode and colours are offered at all: not for a theme the server no longer has.
    public let showsOptions: Bool
    /// The modes there are to choose from; only with ``ThemeModeSupport/both`` is there a choice.
    public let modeSupport: ThemeModeSupport
    /// The mode in force; `nil` for a theme that has none.
    public let mode: ProfileThemeMode?
    /// Whether the theme drawn sets the primary colour itself, so none can be chosen.
    public let setsPrimaryColor: Bool
    /// Whether the theme drawn sets the accent colour itself, so none can be chosen.
    public let setsAccentColor: Bool
    public let primaryColor: ThemeColor
    public let accentColor: ThemeColor
    /// Whether a colour was chosen that the theme leaves to the user, which can be reset.
    public let canResetColors: Bool

    /// - Parameters:
    ///   - themes: the server's themes.
    ///   - saved: what the user's `theme` data holds, `nil` for nothing.
    ///   - isDark: whether the pages are drawn dark now, which decides the default theme drawn.
    ///   - language: the language the names are sorted in.
    public init(themes: DashboardThemes, saved: HADashboardValue?, isDark: Bool, language: String) {
        let locale = Locale(identifier: language)
        self.names = themes.themes.keys.sorted {
            $0.compare($1, options: .caseInsensitive, locale: locale) == .orderedAscending
        }
        let chosen = saved?["theme"]?.stringValue
        self.selection = chosen?.isEmpty == false ? chosen : nil
        self.drawnTheme = selection
            ?? (isDark ? themes.defaultDarkTheme ?? themes.defaultTheme : themes.defaultTheme)

        let custom = drawnTheme == DashboardThemes.defaultName ? nil : themes.themes[drawnTheme]
        self.showsOptions = custom != nil || drawnTheme == DashboardThemes.defaultName
        // With "Use default theme" chosen, the mode picks the server's light or dark default.
        let modePicksDefault = chosen == "" && themes.defaultDarkTheme != nil
        self.modeSupport = modePicksDefault ? .both : custom?.modeSupport ?? .both
        self.mode = switch modeSupport {
        case .both: ProfileThemeMode(dark: saved?["dark"]?.boolValue)
        case .light: .light
        case .dark: .dark
        case .fixed: nil
        }

        let variables = custom.map { $0.variables(isDark: $0.isDark(preferringDark: isDark)) }
        self.setsPrimaryColor = variables?.setsPrimaryColor ?? false
        self.setsAccentColor = variables?.setsAccentColor ?? false
        let savedPrimary = saved?["primaryColor"]?.stringValue
        let savedAccent = saved?["accentColor"]?.stringValue
        // A theme that only sets the palette has its base step as primary colour.
        let primary = setsPrimaryColor
            ? variables?["primary-color"] ?? variables?["ha-color-primary-40"]
            : savedPrimary
        let accent = setsAccentColor ? variables?["accent-color"] : savedAccent
        self.primaryColor = primary.flatMap(ThemeColor.init(css:)) ?? Self.defaultPrimaryColor
        self.accentColor = accent.flatMap(ThemeColor.init(css:)) ?? Self.defaultAccentColor
        self.canResetColors = (savedPrimary?.isEmpty == false && !setsPrimaryColor)
            || (savedAccent?.isEmpty == false && !setsAccentColor)
    }

    /// Whether the server has any theme to pick, without which the frontend disables the picker.
    public var hasThemes: Bool {
        !names.isEmpty
    }

    /// The frontend's own primary colour, `--primary-color` of its default theme.
    public static let defaultPrimaryColor = ThemeColor(red: 0, green: 154, blue: 199)
    /// The frontend's own accent colour.
    public static let defaultAccentColor = ThemeColor(red: 255, green: 152, blue: 0)
}
