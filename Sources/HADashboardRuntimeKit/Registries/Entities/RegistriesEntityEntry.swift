import Foundation

/// An entity's entry in the entity registry in full, as `config/entity_registry/get` answers and
/// `config/entity_registry/update` hands back (`ExtEntityRegistryEntry` of
/// `src/data/entity/entity_registry.ts`).
public struct RegistriesEntityEntry: Equatable, Sendable {
    /// The entry's own id, which stays when the entity id changes.
    public let id: String
    public let entityId: String
    /// The name the user gave. Empty for an entity the user took the name from, `nil` for one
    /// left with its integration's.
    public let name: String?
    /// The name the entity's integration gives it.
    public let originalName: String?
    public let icon: String?
    public let originalIcon: String?
    public let platform: String
    public let configEntryId: String?
    public let configSubentryId: String?
    public let deviceId: String?
    /// The area of the entity's own, `nil` for one that is where its device is.
    public let areaId: String?
    /// What comes before the entity's name in its full name (`next_name_part`).
    public let nextNamePart: String?
    public let labels: [String]
    /// The names voice assistants know the entity by. `nil` among them stands for the entity's
    /// own name.
    public let aliases: [String?]
    public let disabledBy: RegistryDisabler?
    public let hiddenBy: RegistriesEntityHider?
    public let entityCategory: RegistryEntityCategory?
    public let uniqueId: String?
    public let translationKey: String?
    /// What the user said the entity is, `nil` when that is left to its integration.
    public let deviceClass: String?
    /// What the entity's integration says it is.
    public let originalDeviceClass: String?
    /// The options the entry keeps, by the domain that reads them (`sensor`, `lock`,
    /// `conversation`…).
    public let options: [String: HADashboardValue]
    public let capabilities: [String: HADashboardValue]?
    /// The category the entity is in, by scope.
    public let categories: [String: String]
    public let createdAt: Double?
    public let modifiedAt: Double?

    public init(
        id: String = "",
        entityId: String,
        name: String? = nil,
        originalName: String? = nil,
        icon: String? = nil,
        originalIcon: String? = nil,
        platform: String = "",
        configEntryId: String? = nil,
        configSubentryId: String? = nil,
        deviceId: String? = nil,
        areaId: String? = nil,
        nextNamePart: String? = nil,
        labels: [String] = [],
        aliases: [String?] = [],
        disabledBy: RegistryDisabler? = nil,
        hiddenBy: RegistriesEntityHider? = nil,
        entityCategory: RegistryEntityCategory? = nil,
        uniqueId: String? = nil,
        translationKey: String? = nil,
        deviceClass: String? = nil,
        originalDeviceClass: String? = nil,
        options: [String: HADashboardValue] = [:],
        capabilities: [String: HADashboardValue]? = nil,
        categories: [String: String] = [:],
        createdAt: Double? = nil,
        modifiedAt: Double? = nil
    ) {
        self.id = id
        self.entityId = entityId
        self.name = name
        self.originalName = originalName
        self.icon = icon
        self.originalIcon = originalIcon
        self.platform = platform
        self.configEntryId = configEntryId
        self.configSubentryId = configSubentryId
        self.deviceId = deviceId
        self.areaId = areaId
        self.nextNamePart = nextNamePart
        self.labels = labels
        self.aliases = aliases
        self.disabledBy = disabledBy
        self.hiddenBy = hiddenBy
        self.entityCategory = entityCategory
        self.uniqueId = uniqueId
        self.translationKey = translationKey
        self.deviceClass = deviceClass
        self.originalDeviceClass = originalDeviceClass
        self.options = options
        self.capabilities = capabilities
        self.categories = categories
        self.createdAt = createdAt
        self.modifiedAt = modifiedAt
    }

    /// Reads an entry as the server writes it. `nil` for what has no entity id.
    public init?(value: HADashboardValue) {
        guard let entityId = Self.text(value["entity_id"]), !entityId.isEmpty else {
            return nil
        }
        self.init(
            id: Self.text(value["id"]) ?? "",
            entityId: entityId,
            name: Self.text(value["name"]),
            originalName: Self.text(value["original_name"]),
            icon: Self.text(value["icon"]),
            originalIcon: Self.text(value["original_icon"]),
            platform: Self.text(value["platform"]) ?? "",
            configEntryId: Self.text(value["config_entry_id"]),
            configSubentryId: Self.text(value["config_subentry_id"]),
            deviceId: Self.text(value["device_id"]),
            areaId: Self.text(value["area_id"]),
            nextNamePart: Self.text(value["next_name_part"]),
            labels: (value["labels"]?.arrayValue ?? []).compactMap { Self.text($0) },
            aliases: (value["aliases"]?.arrayValue ?? []).map { Self.text($0) },
            disabledBy: RegistryDisabler(value: value["disabled_by"]),
            hiddenBy: RegistriesEntityHider(value: value["hidden_by"]),
            entityCategory: RegistryEntityCategory(value: value["entity_category"]),
            uniqueId: Self.text(value["unique_id"]),
            translationKey: Self.text(value["translation_key"]),
            deviceClass: Self.text(value["device_class"]),
            originalDeviceClass: Self.text(value["original_device_class"]),
            options: value["options"]?.objectValue ?? [:],
            capabilities: value["capabilities"]?.objectValue,
            categories: (value["categories"]?.objectValue ?? [:]).compactMapValues { Self.text($0) },
            createdAt: value["created_at"]?.doubleValue,
            modifiedAt: value["modified_at"]?.doubleValue
        )
    }

    /// A text of the entry, `nil` for `null` and for what is missing.
    private static func text(_ value: HADashboardValue?) -> String? {
        guard let value, !value.isNull else {
            return nil
        }
        return value.stringValue
    }

    /// The kind of entity: the part of its id before the dot.
    public var domain: String {
        entityId.split(separator: ".", maxSplits: 1).first.map(String.init) ?? ""
    }

    /// The part of the entity's id after its domain, which is the part a user can change.
    public var objectId: String {
        entityId.split(separator: ".", maxSplits: 1, omittingEmptySubsequences: false).dropFirst().first
            .map(String.init) ?? ""
    }

    /// The name of the entity's own: the user's, else its integration's. `nil` when it has
    /// neither, as an entity that stands for its device has (`computeEntityEntryName`).
    public var entryName: String? {
        let ownName = name ?? originalName
        return (ownName ?? "").isEmpty ? nil : ownName
    }

    /// The options the entry keeps for a domain, empty when it keeps none.
    public func options(of domain: String) -> [String: HADashboardValue] {
        options[domain]?.objectValue ?? [:]
    }

    /// The aliases that are names of their own, in their order.
    public var namedAliases: [String] {
        aliases.compactMap { $0 }
    }

    /// Whether the entity's own name is among its aliases (`aliases.includes(null)`).
    public var hasNameAlias: Bool {
        aliases.contains { $0 == nil }
    }
}
