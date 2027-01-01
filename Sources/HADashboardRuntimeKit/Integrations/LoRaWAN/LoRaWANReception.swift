import Foundation

/// How a gateway heard a device's last uplink (`LoRaWANReception`).
public struct LoRaWANReception: Equatable, Sendable {
    public var gatewayId: String
    /// In dBm.
    public var rssi: Double?
    /// In dB.
    public var snr: Double?

    public init(gatewayId: String, rssi: Double? = nil, snr: Double? = nil) {
        self.gatewayId = gatewayId
        self.rssi = rssi
        self.snr = snr
    }

    public init(value: HADashboardValue) {
        self.init(
            gatewayId: value["gateway_id"]?.stringValue ?? "",
            rssi: value["rssi"]?.doubleValue,
            snr: value["snr"]?.doubleValue
        )
    }
}
