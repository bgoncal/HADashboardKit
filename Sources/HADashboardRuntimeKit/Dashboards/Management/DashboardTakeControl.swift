import Foundation

/// Taking control of a dashboard the server generates (`hui-dialog-save-config`): the generated
/// dashboard is stored as it is now, or an empty one in its place, and from then on it is the
/// user's to edit.
public enum DashboardTakeControl {
    /// What "Start with an empty dashboard" stores (`EMPTY_CONFIG`).
    public static let emptyConfig: HADashboardValue = ["views": [["title": "Home"]]]

    /// What is stored: the empty dashboard, or the generated one with its strategies worked out.
    public static func config(startsEmpty: Bool, generated: HADashboardValue) -> HADashboardValue {
        startsEmpty ? emptyConfig : generated
    }

    /// Whether what the server said when asked for a dashboard's configuration means it has none
    /// stored (its `config_not_found` error), which is how a dashboard that is still generated
    /// answers.
    public static func isMissingConfig(_ message: String?) -> Bool {
        guard let message = message?.lowercased() else {
            return false
        }
        return ["config_not_found", "no config found", "unknown config specified"].contains { message.contains($0) }
    }
}
