import Foundation

/// A Z-Wave network as `zwave_js/network_status` describes it (`ZWaveJSNetwork`): the connection
/// to the Z-Wave JS server, and the controller with its nodes.
public struct ZWaveJSNetwork: Equatable, Sendable {
    public var client: ZWaveJSClient
    public var controller: ZWaveJSController

    public init(client: ZWaveJSClient, controller: ZWaveJSController) {
        self.client = client
        self.controller = controller
    }

    public init(value: HADashboardValue) {
        self.init(client: ZWaveJSClient(value: value["client"]), controller: ZWaveJSController(value: value["controller"]))
    }

    /// Whether the integration is connected to the Z-Wave JS server.
    public var isConnected: Bool {
        client.state == .connected
    }

    /// Whether a device can be added or removed now: connected, and the controller idle or only
    /// listening for SmartStart devices. What the dashboard's and the options' buttons are
    /// disabled by.
    public var allowsInclusion: Bool {
        isConnected && controller.inclusionState.allowsInclusion
    }

    /// The nodes that no longer answer.
    public var offlineCount: Int {
        controller.nodes.filter { $0.status == .dead }.count
    }

    /// The nodes included but whose interview has not completed, the dead ones aside.
    public var notReadyCount: Int {
        controller.nodes.filter { !$0.isReady && $0.status != .dead }.count
    }
}
