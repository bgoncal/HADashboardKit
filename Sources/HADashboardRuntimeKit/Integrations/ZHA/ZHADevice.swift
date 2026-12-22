import Foundation

/// A device of the Zigbee network (`ZHADevice`), as `zha/devices`, `zha/device` and the pairing
/// messages carry it.
public struct ZHADevice: Equatable, Sendable, Identifiable {
    public var ieee: String
    public var name: String
    public var userGivenName: String?
    public var isAvailable: Bool
    /// The network address, a number the frontend writes in hexadecimal.
    public var nwk: Int?
    public var lqi: Double?
    public var rssi: Double?
    /// When the device was last heard from, as the server writes it.
    public var lastSeen: String?
    public var manufacturer: String?
    public var model: String?
    public var quirkApplied: Bool
    public var quirkClass: String?
    public var entities: [ZHAEntityReference]
    public var manufacturerCode: Int?
    /// The device's id in the device registry.
    public var deviceRegistryId: String?
    public var powerSource: String?
    public var areaId: String?
    public var deviceType: ZHADeviceType
    public var isActiveCoordinator: Bool
    /// The device's Zigbee signature, as the server sends it.
    public var signature: HADashboardValue?
    public var neighbors: [ZHANeighbor]
    public var pairingStatus: ZHAPairingStatus?

    public init(
        ieee: String,
        name: String,
        userGivenName: String? = nil,
        isAvailable: Bool = true,
        nwk: Int? = nil,
        lqi: Double? = nil,
        rssi: Double? = nil,
        lastSeen: String? = nil,
        manufacturer: String? = nil,
        model: String? = nil,
        quirkApplied: Bool = false,
        quirkClass: String? = nil,
        entities: [ZHAEntityReference] = [],
        manufacturerCode: Int? = nil,
        deviceRegistryId: String? = nil,
        powerSource: String? = nil,
        areaId: String? = nil,
        deviceType: ZHADeviceType = .unknown,
        isActiveCoordinator: Bool = false,
        signature: HADashboardValue? = nil,
        neighbors: [ZHANeighbor] = [],
        pairingStatus: ZHAPairingStatus? = nil
    ) {
        self.ieee = ieee
        self.name = name
        self.userGivenName = userGivenName
        self.isAvailable = isAvailable
        self.nwk = nwk
        self.lqi = lqi
        self.rssi = rssi
        self.lastSeen = lastSeen
        self.manufacturer = manufacturer
        self.model = model
        self.quirkApplied = quirkApplied
        self.quirkClass = quirkClass
        self.entities = entities
        self.manufacturerCode = manufacturerCode
        self.deviceRegistryId = deviceRegistryId
        self.powerSource = powerSource
        self.areaId = areaId
        self.deviceType = deviceType
        self.isActiveCoordinator = isActiveCoordinator
        self.signature = signature
        self.neighbors = neighbors
        self.pairingStatus = pairingStatus
    }

    public init?(value: HADashboardValue) {
        guard let ieee = value["ieee"]?.stringValue else {
            return nil
        }
        self.init(
            ieee: ieee,
            name: value["name"]?.stringValue ?? "",
            userGivenName: value["user_given_name"]?.stringValue,
            isAvailable: value["available"]?.boolValue ?? false,
            nwk: value["nwk"]?.intValue,
            lqi: value["lqi"]?.doubleValue,
            rssi: value["rssi"]?.doubleValue,
            lastSeen: value["last_seen"]?.stringValue,
            manufacturer: value["manufacturer"]?.stringValue,
            model: value["model"]?.stringValue,
            quirkApplied: value["quirk_applied"]?.boolValue ?? false,
            quirkClass: value["quirk_class"]?.stringValue,
            entities: (value["entities"]?.arrayValue ?? []).map(ZHAEntityReference.init(value:)),
            manufacturerCode: value["manufacturer_code"]?.intValue,
            deviceRegistryId: value["device_reg_id"]?.stringValue,
            powerSource: value["power_source"]?.stringValue,
            areaId: value["area_id"]?.stringValue,
            deviceType: ZHADeviceType(name: value["device_type"]?.stringValue),
            isActiveCoordinator: value["active_coordinator"]?.boolValue ?? false,
            signature: value["signature"],
            neighbors: (value["neighbors"]?.arrayValue ?? []).compactMap(ZHANeighbor.init(value:)),
            pairingStatus: value["pairing_status"]?.stringValue.map { ZHAPairingStatus(name: $0) }
        )
    }

    public var id: String { ieee }

    /// The name the user gave the device, or the one it came with.
    public var displayName: String {
        if let userGivenName, !userGivenName.isEmpty {
            return userGivenName
        }
        return name
    }

    /// The source id of a Green Power device that is addressed by one (`formatGreenPowerSrcId`):
    /// eight hexadecimal digits in capitals after `0x`.
    public var greenPowerSourceId: String? {
        guard let sourceId = signature?["src_id"]?.intValue else {
            return nil
        }
        let text = String(sourceId, radix: 16).uppercased()
        return "0x" + String(repeating: "0", count: max(0, 8 - text.count)) + text
    }

    /// Whether devices can be added through this one: a mains-powered router or coordinator.
    public var canAddDevicesVia: Bool {
        powerSource == "Mains" && (deviceType == .router || deviceType == .coordinator)
    }

    /// The tabs of the device's page (`_getTabs`): a Green Power device has its signature only;
    /// routers and the coordinator have neighbours as well.
    public var pageTabs: [ZHADeviceTab] {
        if deviceType == .greenPower {
            return [.signature]
        }
        var tabs: [ZHADeviceTab] = [.clusters, .bindings, .signature]
        if deviceType == .router || deviceType == .coordinator {
            tabs.append(.neighbors)
        }
        return tabs
    }

    /// The devices of a `zha/devices` answer.
    public static func list(from value: HADashboardValue) -> [ZHADevice] {
        (value.arrayValue ?? []).compactMap(ZHADevice.init(value:))
    }

    /// The network address as the frontend writes it (`formatAsPaddedHex`): `0x1a2b`.
    public var formattedNWK: String? {
        nwk.map { ZHADevice.paddedHex($0) }
    }

    /// `formatAsPaddedHex`: four hexadecimal digits after `0x`, in small letters.
    public static func paddedHex(_ number: Int) -> String {
        let text = String(number, radix: 16)
        return "0x" + String(repeating: "0", count: max(0, 4 - text.count)) + text
    }
}
