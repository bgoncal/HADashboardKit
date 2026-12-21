import Foundation

/// An entity of the entity registry in full, as the entities page reads it (`EntityRegistryEntry`
/// of `config/entity_registry/list`): the disabled ones too.
public struct ConfigEntity: Identifiable, Equatable, Sendable {
    public var id: String {
        entityId
    }

    public let entityId: String
    /// The name the user gave it.
    public let name: String?
    /// The name its integration gave it.
    public let originalName: String?
    public let icon: String?
    /// The integration that provides it.
    public let platform: String
    public let configEntryId: String?
    public let deviceId: String?
    public let areaId: String?
    public let labels: [String]
    public let disabledBy: RegistryDisabler?
    public let isHidden: Bool
    public let entityCategory: RegistryEntityCategory?
    /// Whether its name is said after its device's.
    public let hasEntityName: Bool
    /// `nil` for an entity the registry has no unique id for… which the registry has not: every
    /// entry has one.
    public let uniqueId: String?
    /// The category it is in on each page, by the page's scope.
    public let categories: [String: String]

    public init(
        entityId: String,
        name: String? = nil,
        originalName: String? = nil,
        icon: String? = nil,
        platform: String,
        configEntryId: String? = nil,
        deviceId: String? = nil,
        areaId: String? = nil,
        labels: [String] = [],
        disabledBy: RegistryDisabler? = nil,
        isHidden: Bool = false,
        entityCategory: RegistryEntityCategory? = nil,
        hasEntityName: Bool = false,
        uniqueId: String? = nil,
        categories: [String: String] = [:]
    ) {
        self.entityId = entityId
        self.name = name
        self.originalName = originalName
        self.icon = icon
        self.platform = platform
        self.configEntryId = configEntryId
        self.deviceId = deviceId
        self.areaId = areaId
        self.labels = labels
        self.disabledBy = disabledBy
        self.isHidden = isHidden
        self.entityCategory = entityCategory
        self.hasEntityName = hasEntityName
        self.uniqueId = uniqueId
        self.categories = categories
    }

    public init?(value: HADashboardValue) {
        guard let entityId = value["entity_id"]?.stringValue else {
            return nil
        }
        self.init(
            entityId: entityId,
            name: value["name"]?.stringValue,
            originalName: value["original_name"]?.stringValue,
            icon: value["icon"]?.stringValue,
            platform: value["platform"]?.stringValue ?? "",
            configEntryId: value["config_entry_id"]?.stringValue,
            deviceId: value["device_id"]?.stringValue,
            areaId: value["area_id"]?.stringValue,
            labels: value["labels"]?.stringArrayValue ?? [],
            disabledBy: RegistryDisabler(value: value["disabled_by"]),
            isHidden: value["hidden_by"]?.stringValue != nil,
            entityCategory: RegistryEntityCategory(value: value["entity_category"]),
            hasEntityName: value["has_entity_name"]?.boolValue ?? false,
            uniqueId: value["unique_id"]?.stringValue,
            categories: value["categories"]?.objectValue?.compactMapValues(\.stringValue) ?? [:]
        )
    }

    /// Reads the reply to `config/entity_registry/list`.
    public static func list(from value: HADashboardValue) -> [ConfigEntity] {
        (value.arrayValue ?? []).compactMap(ConfigEntity.init(value:))
    }

    public var domain: String {
        String(entityId.prefix { $0 != "." })
    }
}
