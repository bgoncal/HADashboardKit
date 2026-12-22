import Foundation

/// One of an installed app's settings as its page's switches change it: a field of
/// `HassioAddonSetOptionParams`, sent alone to `/addons/<slug>/options`.
public enum AppOptionChange: Equatable, Sendable {
    /// `boot`: whether the app starts with the system.
    case boot(AppBoot)
    /// `watchdog`: whether the app is started again when it crashes.
    case watchdog(Bool)
    /// `auto_update`.
    case autoUpdate(Bool)
    /// `ingress_panel`: whether the app has an entry in the sidebar.
    case ingressPanel(Bool)

    public var data: HADashboardValue {
        switch self {
        case let .boot(boot): ["boot": .string(boot.rawValue)]
        case let .watchdog(isOn): ["watchdog": .bool(isOn)]
        case let .autoUpdate(isOn): ["auto_update": .bool(isOn)]
        case let .ingressPanel(isOn): ["ingress_panel": .bool(isOn)]
        }
    }
}
