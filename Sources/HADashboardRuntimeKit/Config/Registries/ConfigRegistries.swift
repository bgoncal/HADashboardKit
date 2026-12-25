import Foundation

/// The device and entity registries in full and the integrations' entries, which the settings'
/// pages about devices, entities and integrations are read from together.
public struct ConfigRegistries: Equatable, Sendable {
    public let devices: [ConfigDevice]
    public let entities: [ConfigEntity]
    public let configEntries: [ConfigEntry]
    private let devicesById: [String: ConfigDevice]
    private let entriesById: [String: ConfigEntry]
    // What the lists ask for once a row: looked up rather than searched for, which with a few
    // thousand entities took longer than a push lasts.
    private let entitiesByDevice: [String: [ConfigEntity]]
    private let entitiesByEntry: [String: [ConfigEntity]]
    private let devicePositionsByEntry: [String: [Int]]

    public init(devices: [ConfigDevice] = [], entities: [ConfigEntity] = [], configEntries: [ConfigEntry] = []) {
        self.devices = devices
        self.entities = entities
        self.configEntries = configEntries
        self.devicesById = Dictionary(devices.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        self.entriesById = Dictionary(configEntries.map { ($0.entryId, $0) }, uniquingKeysWith: { first, _ in first })
        var entitiesByDevice: [String: [ConfigEntity]] = [:]
        var entitiesByEntry: [String: [ConfigEntity]] = [:]
        for entity in entities {
            if let deviceId = entity.deviceId {
                entitiesByDevice[deviceId, default: []].append(entity)
            }
            if let entryId = entity.configEntryId {
                entitiesByEntry[entryId, default: []].append(entity)
            }
        }
        var devicePositionsByEntry: [String: [Int]] = [:]
        for (position, device) in devices.enumerated() {
            for entryId in device.configEntries {
                devicePositionsByEntry[entryId, default: []].append(position)
            }
        }
        self.entitiesByDevice = entitiesByDevice
        self.entitiesByEntry = entitiesByEntry
        self.devicePositionsByEntry = devicePositionsByEntry
    }

    /// The registries are the same when what was read is; the rest is derived from it.
    public static func == (lhs: ConfigRegistries, rhs: ConfigRegistries) -> Bool {
        lhs.devices == rhs.devices && lhs.entities == rhs.entities && lhs.configEntries == rhs.configEntries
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
        entitiesByDevice[deviceId] ?? []
    }

    /// The entities an integration's entry provides, the disabled ones among them.
    public func entities(ofEntry entryId: String) -> [ConfigEntity] {
        entitiesByEntry[entryId] ?? []
    }

    /// The devices of any of these entries, each once, in the registry's order.
    public func devices(ofEntries entryIds: Set<String>) -> [ConfigDevice] {
        Set(entryIds.flatMap { devicePositionsByEntry[$0] ?? [] }).sorted().map { devices[$0] }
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
