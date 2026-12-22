import Foundation

/// The conditions the frontend has an editor for (`LegacyCondition` of `src/data/automation.ts`),
/// by what `condition` names. A condition an integration offers (`light.is_on`) is `platform`.
public enum AutomationConditionType: String, CaseIterable, Sendable {
    case state
    case numericState = "numeric_state"
    case time
    case sun
    case zone
    case template
    case and
    case or
    case not
    case device
    case trigger
    /// A condition an integration offers, named `<domain>.<name>`, with a target and options.
    case platform
    /// A condition this package does not know.
    case unknown

    /// The types the editor offers to add.
    public static let offered: [AutomationConditionType] = [
        .state, .numericState, .time, .sun, .zone, .template, .trigger, .device, .and, .or, .not,
    ]

    /// Whether the condition holds other conditions (`CONDITION_BUILDING_BLOCKS`).
    public var isBuildingBlock: Bool {
        self == .and || self == .or || self == .not
    }

    /// The type of a condition as written, in any of its shorthands: a template written as a
    /// string, `and:`/`or:`/`not:` with a list, `condition:` with a list.
    public init(_ condition: HADashboardValue) {
        if case .string = condition {
            self = .template
            return
        }
        if condition["condition"]?.arrayValue != nil {
            self = .and
            return
        }
        for block in [AutomationConditionType.and, .or, .not] where condition[block.rawValue] != nil {
            self = block
            return
        }
        guard let name = condition["condition"]?.stringValue else {
            self = .unknown
            return
        }
        if let type = AutomationConditionType(rawValue: name), type != .platform, type != .unknown {
            self = type
        } else {
            self = name.contains(".") ? .platform : .unknown
        }
    }

    /// A condition with its shorthand written out (`expandConditionWithShorthand`): what the
    /// editor edits.
    public static func expanded(_ condition: HADashboardValue) -> HADashboardValue {
        if case let .string(template) = condition {
            return ["condition": "template", "value_template": .string(template)]
        }
        guard var object = condition.objectValue else {
            return condition
        }
        if let list = object["condition"], list.arrayValue != nil {
            object["condition"] = "and"
            object["conditions"] = list
            return .object(object)
        }
        for block in ["and", "or", "not"] {
            if let list = object[block], object["condition"] == nil {
                object[block] = nil
                object["condition"] = .string(block)
                object["conditions"] = list
                return .object(object)
            }
        }
        return condition
    }
}
