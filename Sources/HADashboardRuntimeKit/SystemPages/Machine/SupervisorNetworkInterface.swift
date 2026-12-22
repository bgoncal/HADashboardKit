import Foundation

/// A network interface the Supervisor manages (`NetworkInterface` of `/network/info`), and how it
/// is being changed in the interfaces form (`supervisor-network`). The rules are the frontend's.
public struct SupervisorNetworkInterface: Identifiable, Equatable, Sendable {
    /// Its name: `end0`, `wlan0`.
    public var name: String
    public var type: SupervisorInterfaceType
    public var isPrimary: Bool
    public var isEnabled: Bool
    public var isConnected: Bool
    public var mac: String?
    public var ipv4: SupervisorIPConfiguration?
    public var ipv6: SupervisorIPConfiguration?
    /// The Wi-Fi network it is on.
    public var wifi: SupervisorWifiConfiguration?
    /// The Wi-Fi network picked from a scan to join, with what is typed for it.
    public var chosenWifi: SupervisorWifiConfiguration?

    public var id: String {
        name
    }

    public init(
        name: String,
        type: SupervisorInterfaceType = .ethernet,
        isPrimary: Bool = false,
        isEnabled: Bool = true,
        isConnected: Bool = true,
        mac: String? = nil,
        ipv4: SupervisorIPConfiguration? = nil,
        ipv6: SupervisorIPConfiguration? = nil,
        wifi: SupervisorWifiConfiguration? = nil
    ) {
        self.name = name
        self.type = type
        self.isPrimary = isPrimary
        self.isEnabled = isEnabled
        self.isConnected = isConnected
        self.mac = mac
        self.ipv4 = ipv4
        self.ipv6 = ipv6
        self.wifi = wifi
    }

    public init?(value: HADashboardValue) {
        guard let name = value["interface"]?.stringValue else {
            return nil
        }
        self.init(
            name: name,
            type: value.machineWord("type", unknown: SupervisorInterfaceType.unknown) ?? .unknown,
            isPrimary: value["primary"]?.boolValue ?? false,
            isEnabled: value["enabled"]?.boolValue ?? false,
            isConnected: value["connected"]?.boolValue ?? false,
            mac: value["mac"]?.stringValue,
            ipv4: SupervisorIPConfiguration(value: value["ipv4"]),
            ipv6: SupervisorIPConfiguration(value: value["ipv6"]),
            wifi: SupervisorWifiConfiguration(value: value["wifi"])
        )
    }

    /// The interfaces of a `/network/info` answer, the primary one first.
    public static func interfaces(of info: HADashboardValue?) -> [SupervisorNetworkInterface] {
        let interfaces = (info?["interfaces"]?.arrayValue ?? []).compactMap(SupervisorNetworkInterface.init(value:))
        return interfaces.filter(\.isPrimary) + interfaces.filter { !$0.isPrimary }
    }

    public subscript(version: SupervisorIPVersion) -> SupervisorIPConfiguration? {
        get { version == .ipv4 ? ipv4 : ipv6 }
        set {
            if version == .ipv4 {
                ipv4 = newValue
            } else {
                ipv6 = newValue
            }
        }
    }

    /// Whether a wireless interface has no network yet, joined or picked: its IP settings are
    /// held back until it has one.
    public var isWaitingForNetwork: Bool {
        type == .wireless && chosenWifi?.ssid == nil && wifi?.ssid == nil
    }

    /// Picks a network of a scan to join (`_selectAP`): open until said otherwise, and an IP
    /// version that was disabled gets its addresses automatically.
    public mutating func choose(_ accessPoint: SupervisorAccessPoint) {
        chosenWifi = SupervisorWifiConfiguration(
            mode: accessPoint.mode,
            auth: .open,
            ssid: accessPoint.ssid,
            signal: accessPoint.signal
        )
        for version in SupervisorIPVersion.allCases where self[version]?.method == .disabled {
            self[version]?.method = .auto
        }
    }

    /// "Reset configuration" (`_clear`): addresses automatic, no name servers, and the Wi-Fi
    /// network forgotten, which disables a wireless interface.
    public mutating func reset() {
        for version in SupervisorIPVersion.allCases {
            self[version]?.method = .auto
            self[version]?.nameservers = []
        }
        wifi = nil
        chosenWifi = nil
    }

    /// What is sent to the Supervisor (`_updateNetwork`): each IP version's settings, the network
    /// to join when one was picked, and whether the interface stays enabled (some IP version is,
    /// and a wireless interface has a network).
    public var options: HADashboardValue {
        var options: [String: HADashboardValue] = [:]
        for version in SupervisorIPVersion.allCases {
            options[version.rawValue] = (self[version] ?? SupervisorIPConfiguration()).options
        }
        if let chosenWifi {
            options["wifi"] = chosenWifi.options
        }
        let hasIP = SupervisorIPVersion.allCases.contains { (self[$0]?.method ?? .auto) != .disabled }
        options["enabled"] = .bool(hasIP && (type != .wireless || chosenWifi != nil || wifi != nil))
        return .object(options)
    }
}
