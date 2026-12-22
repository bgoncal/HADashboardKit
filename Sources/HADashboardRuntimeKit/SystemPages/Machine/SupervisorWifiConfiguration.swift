import Foundation

/// The Wi-Fi network an interface is on, or is asked to join (`WifiConfiguration`).
public struct SupervisorWifiConfiguration: Equatable, Sendable {
    /// `infrastructure`, `mesh`, `adhoc` or `ap`, kept as the Supervisor wrote it.
    public var mode: String
    public var auth: SupervisorWifiAuth
    public var ssid: String
    public var signal: Int?
    /// The password, only ever typed: the Supervisor does not hand it back.
    public var psk: String?

    public init(mode: String, auth: SupervisorWifiAuth = .open, ssid: String, signal: Int? = nil, psk: String? = nil) {
        self.mode = mode
        self.auth = auth
        self.ssid = ssid
        self.signal = signal
        self.psk = psk
    }

    /// The network of an interface's `wifi`; `nil` when it is on none.
    public init?(value: HADashboardValue?) {
        guard let value, value.objectValue != nil, let ssid = value["ssid"]?.stringValue else {
            return nil
        }
        self.init(
            mode: value["mode"]?.stringValue ?? "infrastructure",
            auth: value.machineWord("auth", unknown: SupervisorWifiAuth.unknown) ?? .open,
            ssid: ssid,
            signal: value["signal"]?.intValue
        )
    }

    /// What is sent to join it: the password only when the network asks for one.
    public var options: HADashboardValue {
        let sentAuth = auth == .unknown ? SupervisorWifiAuth.open : auth
        var options: [String: HADashboardValue] = [
            "ssid": .string(ssid),
            "mode": .string(mode),
            "auth": .string(sentAuth.rawValue),
        ]
        if sentAuth != .open, let psk {
            options["psk"] = .string(psk)
        }
        return .object(options)
    }
}
