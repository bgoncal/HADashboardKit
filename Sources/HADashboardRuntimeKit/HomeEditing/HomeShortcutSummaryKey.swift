import Foundation

/// The built-in summaries of the home overview's row of shortcuts (`DEFAULT_SUMMARY_KEYS`), which
/// the user can hide and reorder but not remove. Any other key is `unknown` and is dropped, as the
/// frontend drops a summary it no longer has.
public enum HomeShortcutSummaryKey: String, CaseIterable, Sendable {
    case light
    case climate
    case security
    case mediaPlayers = "media_players"
    case maintenance
    case weather
    case energy
    case unknown

    /// The summaries in the order they show when the user has not arranged them.
    public static let defaults = allCases.filter { $0 != .unknown }

    /// The summary's icon by its Material Design name (`HOME_SUMMARIES_ICONS`, and the editor's own
    /// for the weather, which is drawn by a tile).
    public var icon: String {
        switch self {
        case .light: "mdi:lamps"
        case .climate: "mdi:home-thermometer"
        case .security: "mdi:security"
        case .mediaPlayers: "mdi:multimedia"
        case .maintenance: "mdi:wrench"
        case .weather: "mdi:weather-partly-cloudy"
        case .energy: "mdi:lightning-bolt"
        case .unknown: "mdi:help-circle-outline"
        }
    }

    /// The name of the theme colour the icon is drawn in (`HOME_SUMMARIES_COLORS`).
    public var color: String {
        switch self {
        case .light: "amber"
        case .climate: "deep-orange"
        case .security: "blue-grey"
        case .mediaPlayers: "blue"
        case .maintenance: "grey"
        case .weather: "teal"
        case .energy: "amber"
        case .unknown: "grey"
        }
    }
}
