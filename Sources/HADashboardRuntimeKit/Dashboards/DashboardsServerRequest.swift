import Foundation

/// What the pages of the dashboards slice read from the server or ask it to do (dashboards and
/// their resources, the energy configuration, the sidebar, multi-factor authentication, an
/// entity's favourites), each with its WebSocket command and the fields it is sent with, as the
/// frontend sends them (`src/data/lovelace/dashboard.ts`, `lovelace/resource.ts`, `panel.ts`,
/// `frontend.ts`, `energy.ts`, `recorder.ts`, `auth.ts`, `entity/entity_registry.ts`, `vacuum.ts`).
public enum DashboardsServerRequest: Equatable, Sendable {
    // MARK: Dashboards

    /// The users' dashboards (`lovelace/dashboards/list`).
    case dashboards
    /// The sidebar's panels, the built-in dashboards among them (`get_panels`).
    case panels
    /// Makes a dashboard (`lovelace/dashboards/create`).
    case createDashboard(DashboardDraft)
    /// Changes a dashboard's title, icon and who sees it (`lovelace/dashboards/update`).
    case updateDashboard(id: String, DashboardDraft)
    /// Deletes a dashboard and everything on it (`lovelace/dashboards/delete`).
    case deleteDashboard(id: String)
    /// A dashboard's configuration as it is stored (`lovelace/config`), the overview's when no
    /// address is given.
    case dashboardConfig(urlPath: String?, force: Bool)
    /// Stores a whole configuration for a dashboard (`lovelace/config/save`), replacing the one it
    /// had or the one the server generated for it.
    case saveDashboardConfig(urlPath: String?, config: HADashboardValue)
    /// Forgets the configuration stored for a dashboard (`lovelace/config/delete`), which is then as
    /// one nobody edited.
    case deleteDashboardConfig(urlPath: String?)
    /// Changes how a built-in panel is listed (`frontend/update_panel`); a field that is `null`
    /// goes back to what the server gives it.
    case updatePanel(urlPath: String, PanelUpdates)
    /// What the frontend keeps for everyone under a key (`frontend/get_system_data`).
    case systemData(DashboardsSystemDataKey)
    /// Saves what the frontend keeps for everyone under a key (`frontend/set_system_data`).
    case saveSystemData(DashboardsSystemDataKey, HADashboardValue)

    // MARK: Resources

    /// Whether the resources are kept by the server or written in YAML (`lovelace/info`).
    case lovelaceInfo
    /// The resources the dashboards load (`lovelace/resources`).
    case resources
    case createResource(type: DashboardResourceType, url: String)
    case updateResource(id: String, type: DashboardResourceType, url: String)
    case deleteResource(id: String)

    // MARK: Sidebar

    /// What the frontend keeps for the user under a key (`frontend/get_user_data`).
    case userData(DashboardsUserDataKey)
    /// Saves what the frontend keeps for the user under a key (`frontend/set_user_data`).
    case saveUserData(DashboardsUserDataKey, HADashboardValue)

    // MARK: Multi-factor authentication

    /// Starts setting up a module (`auth/setup_mfa` with the module's id).
    case startMFASetup(moduleId: String)
    /// Answers a step of the set-up (`auth/setup_mfa` with the flow's id).
    case submitMFASetup(flowId: String, userInput: HADashboardValue)
    /// Stops a module asking the user (`auth/depose_mfa`).
    case disableMFA(moduleId: String)

    // MARK: Energy configuration

    /// The energy sources, devices and fixed costs (`energy/get_prefs`).
    case energyPreferences
    /// Saves the parts of the energy configuration that are given (`energy/save_prefs`): each part
    /// is stored whole.
    case saveEnergyPreferences(HADashboardValue)
    /// The cost sensors the server made and the integrations that forecast solar production
    /// (`energy/info`).
    case energyInfo
    /// What is wrong with the energy configuration (`energy/validate`).
    case validateEnergy
    /// The statistics the recorder keeps, of a kind or all (`recorder/list_statistic_ids`).
    case statisticIds(type: StatisticKind?)
    /// The names and units of some statistics (`recorder/get_statistics_metadata`).
    case statisticsMetadata(ids: [String])
    /// The config entries of an integration, of some kinds of integration (`config_entries/get`
    /// with its `type_filter`): the services of the integrations that forecast solar production.
    case configEntries(domain: String, types: [String])

    // MARK: Entity details

    /// Saves options the frontend keeps on an entity under a domain
    /// (`config/entity_registry/update` with `options_domain` and `options`): a light's or a
    /// cover's favourites.
    case updateEntityOptions(entityId: String, domain: String, options: HADashboardValue)
    /// An entity's registry entry with its options (`config/entity_registry/get`).
    case entityRegistryEntry(entityId: String)
    /// The segments a vacuum can clean (`vacuum/get_segments`).
    case vacuumSegments(entityId: String)

    /// The WebSocket command (`type`).
    public var command: String {
        switch self {
        case .dashboards: "lovelace/dashboards/list"
        case .panels: "get_panels"
        case .createDashboard: "lovelace/dashboards/create"
        case .updateDashboard: "lovelace/dashboards/update"
        case .deleteDashboard: "lovelace/dashboards/delete"
        case .dashboardConfig: "lovelace/config"
        case .saveDashboardConfig: "lovelace/config/save"
        case .deleteDashboardConfig: "lovelace/config/delete"
        case .updatePanel: "frontend/update_panel"
        case .systemData: "frontend/get_system_data"
        case .saveSystemData: "frontend/set_system_data"
        case .lovelaceInfo: "lovelace/info"
        case .resources: "lovelace/resources"
        case .createResource: "lovelace/resources/create"
        case .updateResource: "lovelace/resources/update"
        case .deleteResource: "lovelace/resources/delete"
        case .userData: "frontend/get_user_data"
        case .saveUserData: "frontend/set_user_data"
        case .startMFASetup, .submitMFASetup: "auth/setup_mfa"
        case .disableMFA: "auth/depose_mfa"
        case .energyPreferences: "energy/get_prefs"
        case .saveEnergyPreferences: "energy/save_prefs"
        case .energyInfo: "energy/info"
        case .validateEnergy: "energy/validate"
        case .statisticIds: "recorder/list_statistic_ids"
        case .statisticsMetadata: "recorder/get_statistics_metadata"
        case .configEntries: "config_entries/get"
        case .updateEntityOptions: "config/entity_registry/update"
        case .entityRegistryEntry: "config/entity_registry/get"
        case .vacuumSegments: "vacuum/get_segments"
        }
    }

    /// The fields the command is sent with, besides its type.
    public var data: HADashboardValue {
        switch self {
        case .dashboards, .panels, .lovelaceInfo, .resources, .energyPreferences, .energyInfo, .validateEnergy:
            [:]
        case let .createDashboard(draft):
            .object(draft.createFields)
        case let .updateDashboard(id, draft):
            .object(draft.updateFields.merging(["dashboard_id": .string(id)]) { _, id in id })
        case let .deleteDashboard(id):
            ["dashboard_id": .string(id)]
        case let .dashboardConfig(urlPath, force):
            // Written out as a dictionary: the value's own literal would leave a `null` out.
            .object(["url_path": urlPath.map(HADashboardValue.string) ?? .null, "force": .bool(force)])
        case let .saveDashboardConfig(urlPath, config):
            .object(["url_path": urlPath.map(HADashboardValue.string) ?? .null, "config": config])
        case let .deleteDashboardConfig(urlPath):
            .object(["url_path": urlPath.map(HADashboardValue.string) ?? .null])
        case let .updatePanel(urlPath, updates):
            .object(updates.fields.merging(["url_path": .string(urlPath)]) { _, urlPath in urlPath })
        case let .systemData(key):
            ["key": .string(key.rawValue)]
        case let .saveSystemData(key, value):
            ["key": .string(key.rawValue), "value": value]
        case let .createResource(type, url):
            ["res_type": .string(type.rawValue), "url": .string(url)]
        case let .updateResource(id, type, url):
            ["resource_id": .string(id), "res_type": .string(type.rawValue), "url": .string(url)]
        case let .deleteResource(id):
            ["resource_id": .string(id)]
        case let .userData(key):
            ["key": .string(key.rawValue)]
        case let .saveUserData(key, value):
            ["key": .string(key.rawValue), "value": value]
        case let .startMFASetup(moduleId):
            ["mfa_module_id": .string(moduleId)]
        case let .submitMFASetup(flowId, userInput):
            ["flow_id": .string(flowId), "user_input": userInput]
        case let .disableMFA(moduleId):
            ["mfa_module_id": .string(moduleId)]
        case let .saveEnergyPreferences(preferences):
            preferences
        case let .statisticIds(type):
            // No kind asked for is no field at all, as the frontend's `undefined` is: the server
            // refuses a `null` there.
            type.map { .object(["statistic_type": .string($0.rawValue)]) } ?? .object([:])
        case let .statisticsMetadata(ids):
            ["statistic_ids": .array(ids.map(HADashboardValue.string))]
        case let .configEntries(domain, types):
            ["type_filter": .array(types.map(HADashboardValue.string)), "domain": .string(domain)]
        case let .updateEntityOptions(entityId, domain, options):
            ["entity_id": .string(entityId), "options_domain": .string(domain), "options": options]
        case let .entityRegistryEntry(entityId):
            ["entity_id": .string(entityId)]
        case let .vacuumSegments(entityId):
            ["entity_id": .string(entityId)]
        }
    }

    /// The whole message, as it goes over the WebSocket.
    public var message: HADashboardValue {
        .object((data.objectValue ?? [:]).merging(["type": .string(command)]) { _, type in type })
    }

    /// Whether it changes anything on the server.
    public var changesServer: Bool {
        switch self {
        case .dashboards, .panels, .dashboardConfig, .systemData, .lovelaceInfo, .resources, .userData,
             .energyPreferences, .energyInfo, .validateEnergy, .statisticIds, .statisticsMetadata, .configEntries,
             .entityRegistryEntry, .vacuumSegments:
            false
        case .createDashboard, .updateDashboard, .deleteDashboard, .saveDashboardConfig,
             .deleteDashboardConfig, .updatePanel, .saveSystemData, .createResource, .updateResource,
             .deleteResource, .saveUserData, .startMFASetup, .submitMFASetup, .disableMFA, .saveEnergyPreferences,
             .updateEntityOptions:
            true
        }
    }

    /// Whether what it does cannot be taken back: the pages ask first, as the frontend does.
    public var isDestructive: Bool {
        switch self {
        case .deleteDashboard, .deleteResource, .disableMFA:
            true
        default:
            false
        }
    }

    /// Whether the server only does it for an administrator.
    public var requiresAdmin: Bool {
        switch self {
        case .createDashboard, .updateDashboard, .deleteDashboard, .saveDashboardConfig,
             .deleteDashboardConfig, .updatePanel, .saveSystemData, .createResource, .updateResource,
             .deleteResource, .saveEnergyPreferences, .validateEnergy, .updateEntityOptions, .entityRegistryEntry,
             .configEntries:
            true
        default:
            false
        }
    }
}
