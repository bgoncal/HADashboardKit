import Foundation

/// The three things an automation is made of, and what the editor's rows hold: what starts it,
/// what has to hold, what it does. A script only has actions.
public enum AutomationElementKind: String, CaseIterable, Sendable {
    case trigger
    case condition
    case action
    /// A kind this package does not know.
    case unknown

    public init(_ rawValue: String?) {
        self = rawValue.flatMap(AutomationElementKind.init(rawValue:)) ?? .unknown
    }

    /// The fields of the row holding an element, as opposed to the configuration of its type: the
    /// frontend's `TRIGGER_ROW_CONFIG_KEYS`, `CONDITION_ROW_CONFIG_KEYS`, `ACTION_ROW_CONFIG_KEYS`.
    /// An editor that builds its value from scratch carries these over.
    public var rowKeys: [String] {
        switch self {
        case .trigger: ["alias", "note", "id", "enabled", "variables"]
        case .condition: ["alias", "note", "enabled"]
        case .action: ["alias", "note", "enabled", "continue_on_error"]
        case .unknown: []
        }
    }
}
