import Foundation

/// How a card's options write the pieces a line about an entity is made of. `primary` and
/// `secondary` list them as mappings, `name` may be a text or a single name, and `state_content` has
/// a word for each.
public enum DashboardContentNotation: Sendable {
    /// `primary`: `[{type: name, name: device}, {type: text, text: …}]`.
    case content
    /// `name`: `Lamp`, `{type: device}` or a list of them.
    case name
    /// `state_content`: `state` or `[state, last_changed]`.
    case words

    /// The pieces of a value, each as it was written: what is not understood is kept.
    public func items(_ value: HADashboardValue?) -> [HADashboardValue] {
        switch value {
        case let .array(items): items
        case let .string(text): switch self {
            case .words: [.string(text)]
            case .content, .name: text.isEmpty ? [] : [["type": "text", "text": .string(text)]]
            }
        case let .object(object): self == .name ? [.object(object)] : []
        default: []
        }
    }

    /// What a piece says.
    public func part(_ item: HADashboardValue) -> HADashboardEntityContentPart {
        switch self {
        case .content: HADashboardEntityContentPart(value: item)
        case .name: HADashboardEntityContentPart(nameItem: item)
        case .words: HADashboardEntityContentPart(stateContentWord: item.stringValue ?? "")
        }
    }

    /// A piece as this notation writes it, `nil` for one it has no words for.
    public func item(_ part: HADashboardEntityContentPart) -> HADashboardValue? {
        switch self {
        case .content:
            part.value
        case .name:
            switch part {
            case let .name(type): type == .unknown ? nil : ["type": .string(type.rawValue)]
            case .text: part.value
            default: nil
            }
        case .words:
            part.stateContentKey.map(HADashboardValue.string)
        }
    }

    /// The value the pieces are written as.
    public func value(_ items: [HADashboardValue]) -> HADashboardValue? {
        switch self {
        case .content:
            return .array(items)
        case .name:
            guard let first = items.first else {
                return ""
            }
            guard items.count == 1 else {
                return .array(items)
            }
            return first["type"] == "text" ? first["text"] ?? "" : first
        case .words:
            return items.isEmpty ? nil : items.count == 1 ? items[0] : .array(items)
        }
    }
}
