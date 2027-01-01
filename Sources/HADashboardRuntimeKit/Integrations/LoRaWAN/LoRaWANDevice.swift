import Foundation

/// A device of a LoRaWAN network (`LoRaWANDevice`): what it is, whether Home Assistant has a
/// device for it, when it was last heard, and by which gateways.
public struct LoRaWANDevice: Equatable, Sendable, Identifiable {
    public var devEUI: String
    public var ownName: String
    public var manufacturer: String?
    public var model: String?
    public var applicationId: String?
    /// The registry's device; `nil` for one no integration sets up.
    public var deviceId: String?
    public var connection: LoRaWANConnection
    public var support: LoRaWANDeviceSupport
    public var lastUplink: Date?
    public var lastJoin: Date?
    public var lastStatus: Date?
    /// How the gateways heard the last uplink.
    public var receptions: [LoRaWANReception]
    public var batteryLevel: Double?
    public var hasExternalPower: Bool
    /// In dB.
    public var downlinkMargin: Double?

    public init(
        devEUI: String,
        ownName: String = "",
        manufacturer: String? = nil,
        model: String? = nil,
        applicationId: String? = nil,
        deviceId: String? = nil,
        connection: LoRaWANConnection,
        support: LoRaWANDeviceSupport = .supported,
        lastUplink: Date? = nil,
        lastJoin: Date? = nil,
        lastStatus: Date? = nil,
        receptions: [LoRaWANReception] = [],
        batteryLevel: Double? = nil,
        hasExternalPower: Bool = false,
        downlinkMargin: Double? = nil
    ) {
        self.devEUI = devEUI
        self.ownName = ownName
        self.manufacturer = manufacturer
        self.model = model
        self.applicationId = applicationId
        self.deviceId = deviceId
        self.connection = connection
        self.support = support
        self.lastUplink = lastUplink
        self.lastJoin = lastJoin
        self.lastStatus = lastStatus
        self.receptions = receptions
        self.batteryLevel = batteryLevel
        self.hasExternalPower = hasExternalPower
        self.downlinkMargin = downlinkMargin
    }

    public init?(value: HADashboardValue) {
        guard let devEUI = value["dev_eui"]?.stringValue,
              let connection = LoRaWANConnection(value: value["connection"]) else {
            return nil
        }
        self.init(
            devEUI: devEUI,
            ownName: value["name"]?.stringValue ?? "",
            manufacturer: Self.filled(value["manufacturer"]),
            model: Self.filled(value["model"]),
            applicationId: Self.filled(value["application_id"]),
            deviceId: Self.filled(value["device_id"]),
            connection: connection,
            support: LoRaWANDeviceSupport(name: value["support"]?.stringValue),
            lastUplink: ServerDate.date(value["last_uplink"]),
            lastJoin: ServerDate.date(value["last_join"]),
            lastStatus: ServerDate.date(value["last_status"]),
            receptions: (value["receptions"]?.arrayValue ?? []).map(LoRaWANReception.init(value:)),
            batteryLevel: value["battery_level"]?.doubleValue,
            hasExternalPower: value["external_power_source"]?.boolValue ?? false,
            downlinkMargin: value["downlink_margin"]?.doubleValue
        )
    }

    /// A device is one connection's: two connections to the same network server list it twice.
    public var id: String {
        "\(connection.id):\(devEUI)"
    }

    /// Its name, or its DevEUI when it has none.
    public var name: String {
        ownName.isEmpty ? devEUI : ownName
    }

    /// Who made it and its model, or its DevEUI when neither is known.
    public var identity: String {
        let parts = [manufacturer, model].compactMap { $0 }
        return parts.isEmpty ? devEUI : parts.joined(separator: " · ")
    }

    /// `strongestLoRaWANReception`: the reception with the highest RSSI, among those that have
    /// one.
    public var strongestReception: LoRaWANReception? {
        receptions.reduce(nil) { strongest, reception in
            guard let rssi = reception.rssi else {
                return strongest
            }
            return rssi > (strongest?.rssi ?? -.infinity) ? reception : strongest
        }
    }

    /// The device's page, when an integration set it up.
    public var pageAddress: String? {
        deviceId.map { "/config/devices/device/\($0)" }
    }

    private static func filled(_ value: HADashboardValue?) -> String? {
        value?.stringValue.flatMap { $0.isEmpty ? nil : $0 }
    }
}
