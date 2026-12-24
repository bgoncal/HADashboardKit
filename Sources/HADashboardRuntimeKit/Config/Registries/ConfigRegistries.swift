import Foundation

/// The device and entity registries in full and the integrations' entries, which the settings'
/// pages about devices, entities and integrations are read from together.
public struct ConfigRegistries: Equatable, Sendable {
    public let devices: [ConfigDevice]
    public let entities: [ConfigEntity]
    public let configEntries: [ConfigEntry]
    private let devicesById: [String: ConfigDevice]
    private let entriesById: [String: ConfigEntry]

    public init(devices: [ConfigDevice] = [], entities: [ConfigEntity] = [], configEntries: [ConfigEntry] = []) {
        self.devices = devices
        self.entities = entities
        self.configEntries = configEntries
        self.devicesById = Dictionary(devices.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        self.entriesById = Dictionary(configEntries.map { ($0.entryId, $0) }, uniquingKeysWith: { first, _ in first })
    }

    public func device(_ id: String?) -> ConfigDevice? {
        id.flatMap { devicesById[$0] }
    }

    public func entry(_ id: String?) -> ConfigEntry? {
        id.flatMap { entriesById[$0] }
    }

    /// The integrations that provide a device, the main one first.
    public func domains(of device: ConfigDevice) -> [String] {
        var seen = Set<String>()
        return device.orderedConfigEntries.compactMap { entry($0)?.domain }.filter { seen.insert($0).inserted }
    }

    /// The entries of an integration, by their ids.
    public func entryIds(of domain: String) -> Set<String> {
        Set(configEntries.filter { $0.domain == domain }.map(\.entryId))
    }

    /// A device's entities, the disabled ones among them.
    public func entities(ofDevice deviceId: String) -> [ConfigEntity] {
        entities.filter { $0.deviceId == deviceId }
    }

    /// An area's entities: those in it themselves and those of its devices that name no other area.
    public func entities(ofArea areaId: String) -> [ConfigEntity] {
        entities.filter { self.areaId(of: $0) == areaId }
    }

    /// The area a device is in, or the one an entity is in itself or through its device.
    public func areaId(of entity: ConfigEntity) -> String? {
        entity.areaId ?? device(entity.deviceId)?.areaId
    }
}
