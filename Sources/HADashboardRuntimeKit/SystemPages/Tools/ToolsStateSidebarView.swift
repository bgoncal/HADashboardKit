import Foundation

/// What the states tool shows of the entity it has open (`ToolsStateSidebarView`), as a link's
/// `view` names it.
public enum ToolsStateSidebarView: String, CaseIterable, Sendable {
    /// The entity's state and attributes: what a link without `view` opens.
    case details
    /// Setting the entity's state (`view=set_state`).
    case setState = "set_state"
    /// A view this version does not know: the details are shown.
    case unknown

    public init(rawValue: String) {
        switch rawValue {
        case "details": self = .details
        case "set_state": self = .setState
        default: self = .unknown
        }
    }
}
