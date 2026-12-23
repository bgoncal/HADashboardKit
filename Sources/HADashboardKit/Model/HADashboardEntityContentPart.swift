import Foundation

/// One piece of a line of text about an entity: the frontend's `EntityContentPart`.
public enum HADashboardEntityContentPart: Equatable, Sendable {
    case name(HADashboardEntityNameType)
    /// The state, or a variant of it: `last_changed`, `last_updated`, `remaining_time`,
    /// `install_status`.
    case state(variant: String?)
    case attribute(String)
    case text(String)
    case entityId
    case unknown(String)

    /// Reads a piece as `primary` and `secondary` write it: `{type: attribute, attribute: …}`.
    public init(value: HADashboardValue) {
        switch value["type"]?.stringValue {
        case "name":
            self = .name(HADashboardEntityNameType(rawValue: value["name"]?.stringValue ?? "") ?? .unknown)
        case "state":
            self = .state(variant: value["state"]?.stringValue)
        case "attribute":
            self = value["attribute"]?.stringValue.map(HADashboardEntityContentPart.attribute) ?? .unknown("attribute")
        case "text":
            self = .text(value["text"]?.stringValue ?? "")
        case "entity_id":
            self = .entityId
        case let other:
            self = .unknown(other ?? "")
        }
    }

    /// The piece as `primary` and `secondary` write it; `nil` for one that is not known.
    public var value: HADashboardValue? {
        switch self {
        case let .name(type):
            type == .unknown ? nil : ["type": "name", "name": .string(type.rawValue)]
        case let .state(variant):
            variant.map { ["type": "state", "state": .string($0)] } ?? ["type": "state"]
        case let .attribute(attribute):
            ["type": "attribute", "attribute": .string(attribute)]
        case let .text(text):
            ["type": "text", "text": .string(text)]
        case .entityId:
            ["type": "entity_id"]
        case .unknown:
            nil
        }
    }

    /// Reads an entry of the deprecated `name` option: `{type: entity}` or `{type: text, text: …}`.
    public init(nameItem value: HADashboardValue) {
        if value["type"]?.stringValue == "text" {
            self = .text(value["text"]?.stringValue ?? "")
        } else {
            self = .name(HADashboardEntityNameType(rawValue: value["type"]?.stringValue ?? "") ?? .unknown)
        }
    }

    private static let stateVariants: Set<String> = [
        "last_changed", "last_updated", "remaining_time", "install_status",
    ]

    /// Reads an entry of the deprecated `state_content` option, which is a bare word.
    init(stateContent word: String) {
        switch word {
        case "state":
            self = .state(variant: nil)
        case "name":
            self = .name(.entity)
        case "area_name":
            self = .name(.area)
        case "device_name":
            self = .name(.device)
        case "floor_name":
            self = .name(.floor)
        case let variant where Self.stateVariants.contains(variant):
            self = .state(variant: variant)
        default:
            self = .attribute(word)
        }
    }
}
