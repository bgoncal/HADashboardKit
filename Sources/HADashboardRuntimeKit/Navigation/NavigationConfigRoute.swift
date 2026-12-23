import Foundation

/// The settings' pages a link is offered to beside the panels, by the path after `/config/`: the
/// frontend's `CONFIG_SUB_ROUTES`.
public enum NavigationConfigRoute: String, CaseIterable, Sendable {
    case automation
    case scene
    case script
    case tools
    case integrations
    case devices
    case entities

    /// The icon of the page, by its Material Design name.
    public var icon: String {
        switch self {
        case .automation: "mdi:robot"
        case .scene: "mdi:palette"
        case .script: "mdi:script-text"
        case .tools: "mdi:hammer"
        case .integrations: "mdi:puzzle"
        case .devices: "mdi:devices"
        case .entities: "mdi:shape"
        }
    }
}
