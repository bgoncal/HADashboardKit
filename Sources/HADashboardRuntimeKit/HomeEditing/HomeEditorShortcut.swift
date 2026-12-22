import Foundation

/// A row of the home editor's list of summaries and shortcuts.
public enum HomeEditorShortcut: Equatable, Identifiable, Sendable {
    /// A built-in summary, with whether it is hidden.
    case summary(HomeShortcutSummaryKey, isHidden: Bool)
    /// A link the user added.
    case custom(HomeCustomShortcut)

    /// What tells the rows apart, as the frontend's editor keys them.
    public var id: String {
        switch self {
        case let .summary(key, _): "summary:\(key.rawValue)"
        case let .custom(shortcut): "custom:\(shortcut.path)"
        }
    }

    /// The row a saved item is drawn as; `nil` for one the editor has no row for.
    public init?(_ value: HADashboardValue) {
        if value["type"]?.stringValue == "summary" {
            guard let key = value["key"]?.stringValue.flatMap(HomeShortcutSummaryKey.init(rawValue:)),
                  key != .unknown
            else {
                return nil
            }
            self = .summary(key, isHidden: value["hidden"]?.boolValue ?? false)
        } else if let shortcut = HomeCustomShortcut(value) {
            self = .custom(shortcut)
        } else {
            return nil
        }
    }
}
