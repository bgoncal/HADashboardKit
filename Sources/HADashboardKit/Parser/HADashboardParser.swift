import Foundation

/// Reads a Lovelace dashboard configuration into a typed model.
///
/// It reads and nothing else: what the model is for (drawing it, listing it, checking it) is up
/// to whoever asks for it.
///
/// The parser never fails on what is inside a dashboard. An unknown card, badge, action or
/// condition is kept as such with its raw configuration, and a missing field takes the frontend's
/// default. It only throws when the document is not a dashboard at all.
public enum HADashboardParser {
    /// Parses a dashboard written in YAML.
    public static func dashboard(yaml: String) throws -> HADashboard {
        try dashboard(from: HADashboardValue(yaml: yaml))
    }

    /// Parses a dashboard in JSON, for example the reply to `lovelace/config`.
    public static func dashboard(json: Data) throws -> HADashboard {
        try dashboard(from: HADashboardValue(json: json))
    }

    /// Parses a dashboard already read into values, for example one a strategy generated.
    public static func dashboard(from value: HADashboardValue) throws -> HADashboard {
        guard value.objectValue != nil else {
            throw HADashboardParserError.notADashboard
        }
        return HADashboard(value: value)
    }

    /// Parses one view, for example the one a view strategy generated.
    public static func view(from value: HADashboardValue) -> HADashboardView {
        HADashboardView(value: value, index: 0)
    }

    /// Parses one card.
    public static func card(from value: HADashboardValue) -> HADashboardCard {
        HADashboardCard(value: value, index: 0)
    }

    /// Parses one badge.
    public static func badge(from value: HADashboardValue) -> HADashboardBadge {
        HADashboardBadge(value: value, index: 0)
    }

    /// Parses one card written in YAML.
    public static func card(yaml: String) throws -> HADashboardCard {
        try card(from: HADashboardValue(yaml: yaml))
    }
}
