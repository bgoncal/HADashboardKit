import Foundation

/// The pages of the Zigbee panel, by their address under `/config/zha`
/// (`zha-config-dashboard-router.ts`).
public enum ZHARoute: IntegrationPanelRoute {
    /// `/config/zha`, `/config/zha/dashboard`.
    case dashboard
    /// `/config/zha/add`, or `/config/zha/add/<ieee>` to add through one device.
    case add(viaIEEE: String?)
    /// `/config/zha/groups`.
    case groups
    /// `/config/zha/group/<id>`.
    case group(id: Int)
    /// `/config/zha/group-add`.
    case addGroup
    /// `/config/zha/device/<ieee>`, or `/config/zha/device/<ieee>/<tab>` to open on a tab. The
    /// frontend sends an address without a tab on to `clusters`; a tab it does not know opens
    /// `clusters` too.
    case device(ieee: String, tab: ZHADeviceTab?)
    /// `/config/zha/visualization`, or `/config/zha/visualization/<device registry id>` to open
    /// on one device.
    case visualization(deviceId: String?)
    /// `/config/zha/options`.
    case options
    /// `/config/zha/network-info`.
    case networkInfo
    /// `/config/zha/network-health`.
    case networkHealth
    /// `/config/zha/section/<id>`: a section of the configuration other than the options.
    case section(id: String)

    public init?(address: IntegrationAddress) {
        guard let parts = address.parts(underConfigPanel: "zha") else {
            return nil
        }
        switch (parts.first, parts.count) {
        case (nil, _), ("dashboard", 1): self = .dashboard
        case ("add", 1): self = .add(viaIEEE: nil)
        case ("add", 2): self = .add(viaIEEE: parts[1])
        case ("groups", 1): self = .groups
        case ("group", 2):
            guard let id = Int(parts[1]) else {
                return nil
            }
            self = .group(id: id)
        case ("group-add", 1): self = .addGroup
        case ("device", 2): self = .device(ieee: parts[1], tab: nil)
        case ("device", 3): self = .device(ieee: parts[1], tab: ZHADeviceTab(rawValue: parts[2]) ?? .clusters)
        case ("visualization", 1): self = .visualization(deviceId: nil)
        case ("visualization", 2): self = .visualization(deviceId: parts[1])
        case ("options", 1): self = .options
        case ("network-info", 1): self = .networkInfo
        case ("network-health", 1): self = .networkHealth
        case ("section", 2): self = .section(id: parts[1])
        default: return nil
        }
    }

    public var address: String {
        switch self {
        case .dashboard: IntegrationAddress.config("zha", "dashboard")
        case let .add(viaIEEE):
            viaIEEE.map { IntegrationAddress.config("zha", "add", $0) } ?? IntegrationAddress.config("zha", "add")
        case .groups: IntegrationAddress.config("zha", "groups")
        case let .group(id): IntegrationAddress.config("zha", "group", String(id))
        case .addGroup: IntegrationAddress.config("zha", "group-add")
        case let .device(ieee, tab):
            tab.map { IntegrationAddress.config("zha", "device", ieee, $0.rawValue) }
                ?? IntegrationAddress.config("zha", "device", ieee)
        case let .visualization(deviceId):
            deviceId.map { IntegrationAddress.config("zha", "visualization", $0) }
                ?? IntegrationAddress.config("zha", "visualization")
        case .options: IntegrationAddress.config("zha", "options")
        case .networkInfo: IntegrationAddress.config("zha", "network-info")
        case .networkHealth: IntegrationAddress.config("zha", "network-health")
        case let .section(id): IntegrationAddress.config("zha", "section", id)
        }
    }
}
