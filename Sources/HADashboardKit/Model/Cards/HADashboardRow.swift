import Foundation

/// A row of an entities card, whatever it is: the frontend's `LovelaceRowConfig`.
///
/// Every row the configuration lists is here, in order. One with no model is `unknown` and keeps
/// its `type` and its whole configuration.
public struct HADashboardRow: Equatable, Sendable, Identifiable {
    public let id: String
    /// The row's `type`, as written: `divider`, `section`, `custom:slider-entity-row`. `nil` for
    /// a row that has none, which is an entity's.
    public let type: String?
    public let content: HADashboardRowContent
    /// The whole configuration, for what the typed model does not carry.
    public let raw: HADashboardValue

    init(value: HADashboardValue, index: Int) {
        // A bare entity id is an entity row with every default.
        self.type = value["type"]?.stringValue
        self.content = HADashboardRowContent(type: type, value: value, index: index)
        self.raw = value
        let subject = value.stringValue ?? value["entity"]?.stringValue ?? value["label"]?.stringValue
            ?? value["name"]?.stringValue ?? ""
        self.id = "\(index):\(type ?? "entity"):\(subject)"
    }

    static func list(from value: HADashboardValue?) -> [HADashboardRow] {
        (value?.arrayValue ?? []).enumerated().map { index, row in
            HADashboardRow(value: row, index: index)
        }
    }

    /// The types this row holds that have no model, itself included: a conditional row answers
    /// for the row it shows.
    var unknownTypes: [String] {
        switch content {
        case .unknown:
            return [type ?? ""]
        case let .conditional(conditional):
            return conditional.row.unknownTypes
        default:
            return []
        }
    }
}
