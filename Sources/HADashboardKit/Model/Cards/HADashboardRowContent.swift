import Foundation

/// What a row of an entities card is.
public enum HADashboardRowContent: Equatable, Sendable {
    /// An entity, which is what a row with no `type` is. The frontend's typed entity rows
    /// (`simple-entity`, `cover-entity`…) are entity rows too; the row's `type` says which.
    case entity(HADashboardEntityRow)
    /// A line between rows, drawn with the CSS its `style` gives it when it gives any.
    case divider(style: [String: String])
    /// A line with a label over the rows that follow.
    case section(label: String?)
    case text(HADashboardTextRow)
    case weblink(HADashboardWeblinkRow)
    /// One button that runs an action.
    case button(HADashboardButtonRow)
    /// A row of entities drawn as buttons.
    case buttons([HADashboardEntityRow])
    /// One attribute of an entity in place of its state.
    case attribute(HADashboardAttributeRow)
    /// A button that performs an action: `perform-action`, or `call-service` as it was called.
    case performAction(HADashboardActionRow)
    /// A row that casts a dashboard to a Google Cast device.
    case cast(HADashboardCastRow)
    /// A row shown only while its conditions hold.
    indirect case conditional(HADashboardConditionalRow)
    /// A row type with no model (a custom row), or one whose configuration is missing
    /// what it cannot do without. Its type and configuration are in ``HADashboardRow/type`` and
    /// ``HADashboardRow/raw``.
    case unknown

    init(type: String?, value: HADashboardValue, index: Int) {
        let content: HADashboardRowContent? = switch type {
        case nil:
            HADashboardEntityRow(value: value, index: index).map(HADashboardRowContent.entity)
        case "divider":
            .divider(style: value["style"]?.objectValue?.compactMapValues(\.stringValue) ?? [:])
        case "section":
            .section(label: value["label"]?.stringValue)
        case "text":
            HADashboardTextRow(value: value).map(HADashboardRowContent.text)
        case "weblink":
            HADashboardWeblinkRow(value: value).map(HADashboardRowContent.weblink)
        case "button":
            .button(HADashboardButtonRow(value: value))
        case "buttons":
            .buttons((value["entities"]?.arrayValue ?? []).enumerated().compactMap { index, entity in
                HADashboardEntityRow(value: entity, index: index)
            })
        case "attribute":
            HADashboardAttributeRow(value: value).map(HADashboardRowContent.attribute)
        case "perform-action", "call-service":
            HADashboardActionRow(value: value).map(HADashboardRowContent.performAction)
        case "cast":
            .cast(HADashboardCastRow(value: value))
        case "conditional":
            HADashboardConditionalRow(value: value, index: index).map(HADashboardRowContent.conditional)
        case let type? where type.hasSuffix("-entity") && !type.hasPrefix("custom:"):
            // The frontend's own entity rows, named after the kind of entity they are for.
            HADashboardEntityRow(value: value, index: index).map(HADashboardRowContent.entity)
        default:
            nil
        }
        self = content ?? .unknown
    }
}
