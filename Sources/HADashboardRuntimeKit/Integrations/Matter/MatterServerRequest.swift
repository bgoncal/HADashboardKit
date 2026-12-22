import Foundation

/// What the Matter panel and a Matter device's dialogs read from the server or ask it to do, one
/// case per call, with the fields the frontend sends (`src/data/matter.ts`, `src/data/matter-lock.ts`).
public enum MatterServerRequest: IntegrationPanelRequest {
    /// `matter/network_topology`: the nodes of the Matter network and how they reach each other,
    /// as last collected, or collected again when `refresh` is set.
    case networkTopology(refresh: Bool)
    /// `matter/commission`: adds a device by its setup code. `networkOnly` is set for a device
    /// that is already on the network (shared from another controller).
    case commission(code: String, networkOnly: Bool)
    /// `matter/commission_on_network`: accepts a device another controller shared, by its PIN.
    case commissionOnNetwork(pin: Int)
    /// `matter/set_wifi_credentials`: the Wi-Fi network devices are given when they are added.
    case setWifiCredentials(networkName: String, password: String)
    /// `matter/set_thread`: the Thread network (an active operational dataset, as TLV) devices are
    /// given when they are added.
    case setThread(dataset: String)
    /// `matter/node_diagnostics`: what a device's node says of itself.
    case nodeDiagnostics(deviceId: String)
    /// `matter/ping_node`: pings a device on every address the server knows of it.
    case pingNode(deviceId: String)
    /// `matter/open_commissioning_window`: makes a device ready to be added to another controller.
    case openCommissioningWindow(deviceId: String)
    /// `matter/remove_matter_fabric`: takes a controller's access to a device away.
    case removeFabric(deviceId: String, fabricIndex: Int)
    /// `matter/interview_node`: interviews a device again.
    case interviewNode(deviceId: String)
    /// The action `matter.get_lock_info`, answered by entity.
    case lockInfo(entityId: String)
    /// The action `matter.get_lock_users`, answered by entity.
    case lockUsers(entityId: String)
    /// The action `matter.set_lock_user`: adds a user to a lock, or changes one.
    case setLockUser(entityId: String, MatterLockUserParameters)
    /// The action `matter.clear_lock_user`: removes a user from a lock, with its credentials.
    case clearLockUser(entityId: String, userIndex: Int)
    /// The action `matter.set_lock_credential`, answered by entity.
    case setLockCredential(entityId: String, MatterLockCredentialParameters)

    public var message: IntegrationServerMessage {
        switch self {
        case let .networkTopology(refresh):
            .command(type: "matter/network_topology", data: ["refresh": .bool(refresh)])
        case let .commission(code, networkOnly):
            .command(type: "matter/commission", data: ["code": .string(code), "network_only": .bool(networkOnly)])
        case let .commissionOnNetwork(pin):
            .command(type: "matter/commission_on_network", data: ["pin": .number(Double(pin))])
        case let .setWifiCredentials(networkName, password):
            .command(
                type: "matter/set_wifi_credentials",
                data: ["network_name": .string(networkName), "password": .string(password)]
            )
        case let .setThread(dataset):
            .command(type: "matter/set_thread", data: ["thread_operation_dataset": .string(dataset)])
        case let .nodeDiagnostics(deviceId):
            .command(type: "matter/node_diagnostics", data: ["device_id": .string(deviceId)])
        case let .pingNode(deviceId):
            .command(type: "matter/ping_node", data: ["device_id": .string(deviceId)])
        case let .openCommissioningWindow(deviceId):
            .command(type: "matter/open_commissioning_window", data: ["device_id": .string(deviceId)])
        case let .removeFabric(deviceId, fabricIndex):
            .command(
                type: "matter/remove_matter_fabric",
                data: ["device_id": .string(deviceId), "fabric_index": .number(Double(fabricIndex))]
            )
        case let .interviewNode(deviceId):
            .command(type: "matter/interview_node", data: ["device_id": .string(deviceId)])
        case let .lockInfo(entityId):
            Self.action("get_lock_info", data: [:], entityId: entityId, returnsResponse: true)
        case let .lockUsers(entityId):
            Self.action("get_lock_users", data: [:], entityId: entityId, returnsResponse: true)
        case let .setLockUser(entityId, parameters):
            Self.action("set_lock_user", data: parameters.value, entityId: entityId, returnsResponse: false)
        case let .clearLockUser(entityId, userIndex):
            Self.action(
                "clear_lock_user",
                data: ["user_index": .number(Double(userIndex))],
                entityId: entityId,
                returnsResponse: false
            )
        case let .setLockCredential(entityId, parameters):
            Self.action("set_lock_credential", data: parameters.value, entityId: entityId, returnsResponse: true)
        }
    }

    public var changesServer: Bool {
        switch self {
        case .networkTopology, .nodeDiagnostics, .pingNode, .lockInfo, .lockUsers:
            false
        case .commission, .commissionOnNetwork, .setWifiCredentials, .setThread, .openCommissioningWindow,
             .removeFabric, .interviewNode, .setLockUser, .clearLockUser, .setLockCredential:
            true
        }
    }

    public var isDestructive: Bool {
        switch self {
        case .removeFabric, .clearLockUser:
            true
        case .networkTopology, .commission, .commissionOnNetwork, .setWifiCredentials, .setThread, .nodeDiagnostics,
             .pingNode, .openCommissioningWindow, .interviewNode, .lockInfo, .lockUsers, .setLockUser,
             .setLockCredential:
            false
        }
    }

    /// An action of the `matter` domain on a lock entity, as `callService` sends it.
    private static func action(
        _ service: String,
        data: HADashboardValue,
        entityId: String,
        returnsResponse: Bool
    ) -> IntegrationServerMessage {
        .action(
            domain: "matter",
            service: service,
            data: data,
            target: ["entity_id": .string(entityId)],
            returnsResponse: returnsResponse
        )
    }
}
