import Foundation

/// What an element of a `picture-elements` card is: its `type`.
public enum HADashboardElementKind: Equatable, Sendable {
    /// Elements shown only while conditions hold.
    case conditional
    case icon
    case image
    /// A button that performs an action. `action-button` is its newer name.
    case serviceButton
    /// An entity's badge: its state in a circle under its name.
    case stateBadge
    case stateIcon
    /// An entity's state, or one of its attributes, as text.
    case stateLabel
    /// A custom element, or one newer than this version of the package.
    case unknown(String)

    init(type: String) {
        switch type {
        case "conditional": self = .conditional
        case "icon": self = .icon
        case "image": self = .image
        case "service-button", "action-button": self = .serviceButton
        case "state-badge": self = .stateBadge
        case "state-icon": self = .stateIcon
        case "state-label": self = .stateLabel
        default: self = .unknown(type)
        }
    }
}
