import Foundation

/// A Wi-Fi network an interface sees (`AccessPoint`).
public struct SupervisorAccessPoint: Identifiable, Equatable, Sendable {
    public var mode: String
    public var ssid: String
    public var mac: String
    public var frequency: Int?
    public var signal: Int

    public var id: String {
        ssid
    }

    public init(mode: String = "infrastructure", ssid: String, mac: String, frequency: Int? = nil, signal: Int) {
        self.mode = mode
        self.ssid = ssid
        self.mac = mac
        self.frequency = frequency
        self.signal = signal
    }

    public init?(value: HADashboardValue) {
        guard let ssid = value["ssid"]?.stringValue else {
            return nil
        }
        self.init(
            mode: value["mode"]?.stringValue ?? "infrastructure",
            ssid: ssid,
            mac: value["mac"]?.stringValue ?? "",
            frequency: value["frequency"]?.intValue,
            signal: value["signal"]?.intValue ?? 0
        )
    }

    /// The networks of a scan as the form lists them (`_scanForAP`): those with a name, each
    /// once, by its strongest access point, in the order they were first seen replaced.
    public static func networks(of scan: HADashboardValue?) -> [SupervisorAccessPoint] {
        var networks: [SupervisorAccessPoint] = []
        for accessPoint in (scan?["accesspoints"]?.arrayValue ?? []).compactMap(SupervisorAccessPoint.init(value:))
            where !accessPoint.ssid.isEmpty {
            if let existing = networks.first(where: { $0.ssid == accessPoint.ssid }) {
                if accessPoint.signal > existing.signal {
                    networks.removeAll { $0.ssid == accessPoint.ssid }
                    networks.append(accessPoint)
                }
            } else {
                networks.append(accessPoint)
            }
        }
        return networks
    }
}
