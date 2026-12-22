import Foundation

/// The integration's connection to the Z-Wave JS server (`ZWaveJSClient`).
public struct ZWaveJSClient: Equatable, Sendable {
    public var state: ZWaveJSClientState
    public var serverURL: String
    public var serverVersion: String
    public var driverVersion: String

    public init(state: ZWaveJSClientState, serverURL: String = "", serverVersion: String = "", driverVersion: String = "") {
        self.state = state
        self.serverURL = serverURL
        self.serverVersion = serverVersion
        self.driverVersion = driverVersion
    }

    public init(value: HADashboardValue?) {
        self.init(
            state: ZWaveJSClientState(name: value?["state"]?.stringValue),
            serverURL: value?["ws_server_url"]?.stringValue ?? "",
            serverVersion: value?["server_version"]?.stringValue ?? "",
            driverVersion: value?["driver_version"]?.stringValue ?? ""
        )
    }
}
