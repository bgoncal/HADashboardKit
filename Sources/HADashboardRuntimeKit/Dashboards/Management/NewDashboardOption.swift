import Foundation

/// What a new dashboard can start as (`ha-dialog-new-dashboard`): empty, or one of the dashboards
/// the frontend generates, by the strategy's type.
public enum NewDashboardOption: String, CaseIterable, Sendable {
    /// "New dashboard from scratch": one sections view with a heading.
    case empty
    case overviewLegacy = "original-states"
    case map
    case webpage = "iframe"

    /// The generated dashboards, in the frontend's order (`STRATEGIES`).
    public static let strategies: [NewDashboardOption] = [.overviewLegacy, .map, .webpage]

    /// Whether the dashboard has to be configured before it is made (`configRequired`): a
    /// webpage's address.
    public var requiresConfiguration: Bool {
        self == .webpage
    }

    /// The title and icon the kind of dashboard suggests (`getCreateSuggestions`).
    public func suggestion(mapTitle: String) -> (title: String?, icon: String?) {
        self == .map ? (mapTitle, "mdi:map") : (nil, nil)
    }

    /// The configuration the new dashboard is stored with.
    /// - Parameters:
    ///   - sectionTitle: the heading of an empty dashboard's first section
    ///     (`ui.panel.lovelace.editor.section.default_section_title`).
    ///   - options: what a generated dashboard was configured with (a webpage's `url`).
    public func config(sectionTitle: String, options: [String: HADashboardValue] = [:]) -> HADashboardValue {
        switch self {
        case .empty:
            [
                "views": [
                    [
                        "type": "sections",
                        "sections": [
                            ["type": "grid", "cards": [["type": "heading", "heading": .string(sectionTitle)]]],
                        ],
                    ],
                ],
            ]
        case .overviewLegacy, .map, .webpage:
            ["strategy": .object(options.merging(["type": .string(rawValue)]) { _, type in type })]
        }
    }
}
