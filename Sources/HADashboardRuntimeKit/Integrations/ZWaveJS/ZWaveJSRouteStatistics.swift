import Foundation

/// A route between the controller and a node (`ZWaveJSRouteStatistics`).
public struct ZWaveJSRouteStatistics: Equatable, Sendable {
    public var protocolDataRate: ZWaveJSProtocolDataRate
    /// The ids of the devices that repeat along the route.
    public var repeaters: [String]
    /// The signal strength of the ACK frame, in dBm, or one of ``ZWaveJSRSSIError``'s values.
    public var rssi: Int?
    public var repeaterRSSI: [Int]
    /// The ids of the two devices between which the transmission failed most recently.
    public var routeFailedBetween: [String]?

    public init(
        protocolDataRate: ZWaveJSProtocolDataRate,
        repeaters: [String] = [],
        rssi: Int? = nil,
        repeaterRSSI: [Int] = [],
        routeFailedBetween: [String]? = nil
    ) {
        self.protocolDataRate = protocolDataRate
        self.repeaters = repeaters
        self.rssi = rssi
        self.repeaterRSSI = repeaterRSSI
        self.routeFailedBetween = routeFailedBetween
    }

    public init?(value: HADashboardValue?) {
        guard let value, value.objectValue != nil else {
            return nil
        }
        self.init(
            protocolDataRate: ZWaveJSProtocolDataRate(value: value["protocol_data_rate"]),
            repeaters: value["repeaters"]?.arrayValue?.compactMap(\.stringValue) ?? [],
            rssi: value["rssi"]?.intValue,
            repeaterRSSI: value["repeater_rssi"]?.arrayValue?.compactMap(\.intValue) ?? [],
            routeFailedBetween: value["route_failed_between"]?.arrayValue?.compactMap(\.stringValue)
        )
    }
}
