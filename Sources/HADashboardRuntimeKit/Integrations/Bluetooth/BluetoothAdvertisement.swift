import Foundation

/// An advertisement a scanner heard (`BluetoothDeviceData`).
public struct BluetoothAdvertisement: Equatable, Identifiable, Sendable {
    public var address: String
    public var connectable: Bool
    /// Manufacturer ids to their data, as hexadecimal text.
    public var manufacturerData: [String: String]
    public var name: String
    public var rssi: Int
    /// Service UUIDs to their data, as hexadecimal text.
    public var serviceData: [String: String]
    public var serviceUUIDs: [String]
    /// The address of the scanner that heard it.
    public var source: String
    /// When it was heard, in seconds since 1970.
    public var time: Double
    public var txPower: Int?
    /// The whole advertisement, as hexadecimal text, when the scanner keeps it.
    public var raw: String?
    /// What the server sent, to copy as the frontend's dialog does.
    public var value: HADashboardValue

    public var id: String { address }

    public var date: Date {
        Date(timeIntervalSince1970: time)
    }

    public init?(value: HADashboardValue) {
        guard let address = value["address"]?.stringValue else {
            return nil
        }
        self.address = address
        self.connectable = value["connectable"]?.boolValue ?? false
        self.manufacturerData = Self.texts(value["manufacturer_data"])
        self.name = value["name"]?.stringValue ?? ""
        self.rssi = value["rssi"]?.intValue ?? 0
        self.serviceData = Self.texts(value["service_data"])
        self.serviceUUIDs = value["service_uuids"]?.arrayValue?.compactMap(\.stringValue) ?? []
        self.source = value["source"]?.stringValue ?? ""
        self.time = value["time"]?.doubleValue ?? 0
        self.txPower = value["tx_power"]?.intValue
        self.raw = value["raw"]?.stringValue
        self.value = value
    }

    private static func texts(_ value: HADashboardValue?) -> [String: String] {
        (value?.objectValue ?? [:]).compactMapValues(\.stringValue)
    }
}
