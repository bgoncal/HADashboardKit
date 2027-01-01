import Foundation

/// The pages of the LoRaWAN panel, by their address under `/config/lorawan`
/// (`lorawan-config-panel`).
public enum LoRaWANRoute: IntegrationPanelRoute {
    /// `/config/lorawan`, `/config/lorawan/overview`.
    case overview
    case connections
    /// `/config/lorawan/devices`: the devices, of one connection (`?connection=<entry id>`) or of
    /// all, grouped by their connection (`?group=connection`) or in one list.
    case devices(connection: String?, isGroupedByConnection: Bool)
    case topology

    private static let connectionGroup = "connection"

    public init?(address: IntegrationAddress) {
        guard let parts = address.parts(underConfigPanel: "lorawan") else {
            return nil
        }
        switch parts {
        case [], ["overview"], ["dashboard"]:
            self = .overview
        case ["connections"]:
            self = .connections
        case ["devices"]:
            self = .devices(
                connection: address.query["connection"].flatMap { $0.isEmpty ? nil : $0 },
                isGroupedByConnection: address.query["group"] == Self.connectionGroup
            )
        case ["topology"]:
            self = .topology
        default:
            return nil
        }
    }

    public var address: String {
        switch self {
        case .overview:
            IntegrationAddress.config("lorawan")
        case .connections:
            IntegrationAddress.config("lorawan", "connections")
        case let .devices(connection, isGroupedByConnection):
            IntegrationAddress.config("lorawan", "devices", query: [
                "connection": connection,
                "group": isGroupedByConnection ? Self.connectionGroup : nil,
            ])
        case .topology:
            IntegrationAddress.config("lorawan", "topology")
        }
    }
}
