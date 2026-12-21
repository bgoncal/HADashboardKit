import Foundation

/// What the settings' pages about the home's registries read from the server, with the fields
/// its command is sent with, as the frontend sends them. Which command that is, is the host's to
/// name.
public enum ConfigServerRequest: Hashable, Sendable {
    /// `config/area_registry/list`.
    case areas
    /// `config/floor_registry/list`.
    case floors
    /// `config/device_registry/list`.
    case devices
    /// `config/entity_registry/list`: every entry in full, the disabled ones among them.
    case entities
    /// `config_entries/get`: the integrations' entries, of some types only when `types` is not
    /// empty.
    case configEntries(types: [ConfigEntryType])
    /// `config/label_registry/list`.
    case labels
    /// `config/category_registry/list`, for the pages of one scope.
    case categories(scope: ConfigCategoryScope)
    /// `tag/list`.
    case tags
    /// `person/list`: the people set up in the interface and those in YAML.
    case persons
    /// `zone/list`: the zones set up in the interface.
    case zones
    /// `config/auth/list`.
    case users
    /// `search/related`: what an item has to do with.
    case related(RelatedItemType, id: String)
    /// `automation/config`: an automation as it was written.
    case automationConfiguration(entityId: String)
    /// `script/config`: a script as it was written.
    case scriptConfiguration(entityId: String)

    /// The fields the command is sent with, besides its type.
    public var data: HADashboardValue {
        switch self {
        case .areas, .floors, .devices, .entities, .labels, .tags, .persons, .zones, .users:
            [:]
        case let .configEntries(types):
            types.isEmpty ? [:] : ["type_filter": .array(types.map { .string($0.rawValue) })]
        case let .categories(scope):
            ["scope": .string(scope.rawValue)]
        case let .related(type, id):
            ["item_type": .string(type.rawValue), "item_id": .string(id)]
        case let .automationConfiguration(entityId), let .scriptConfiguration(entityId):
            ["entity_id": .string(entityId)]
        }
    }
}
