import Foundation

/// What the Zigbee panel follows on the server, one case per subscription, with the fields the
/// frontend sends. Both start something when they are opened, so neither is opened again after a
/// reconnect (`resubscribe: false`).
public enum ZHAServerSubscription: IntegrationPanelSubscription {
    /// `zha/devices/permit`: opens the network for joining for `duration` seconds (the whole
    /// network, or through one device when `ieee` is given) and sends the devices that join as
    /// they are interviewed, with the integration's log. Closing it closes the network.
    case permitJoin(duration: Int, ieee: String?)
    /// `zha/devices/reconfigure`: configures a device again (bindings and reporting) and sends
    /// what each cluster answered.
    case reconfigure(ieee: String)

    /// How long the frontend opens the network for: 254 seconds.
    public static let permitDuration = 254

    public var message: IntegrationServerMessage {
        switch self {
        case let .permitJoin(duration, ieee):
            var data: [String: HADashboardValue] = ["duration": .number(Double(duration))]
            if let ieee {
                data["ieee"] = .string(ieee)
            }
            return .command(type: "zha/devices/permit", data: .object(data))
        case let .reconfigure(ieee):
            return .command(type: "zha/devices/reconfigure", data: ["ieee": .string(ieee)])
        }
    }

    public var changesServer: Bool {
        true
    }

    public var isDestructive: Bool {
        false
    }
}
