import Foundation

/// What the registry editors and the device, entity, helper and integration dialogs read from the
/// server or ask it to change, as the frontend asks it (`src/data/*.ts`): each case knows the
/// WebSocket command or the REST call it is, the fields it is sent with, whether it changes the
/// server and whether what it does cannot be undone.
///
/// The values of a `create` and the changes of an `update` are the fields as the server takes them
/// (`AreaRegistryEntryMutableParams` and its like); the drafts of each editor write them.
public enum RegistriesServerRequest: Equatable, Sendable {
    // MARK: Areas and floors (`data/area/area_registry.ts`, `data/floor_registry.ts`)

    case createArea(values: [String: HADashboardValue])
    case updateArea(areaId: String, changes: [String: HADashboardValue])
    case deleteArea(areaId: String)
    case reorderAreas(areaIds: [String])
    case createFloor(values: [String: HADashboardValue])
    case updateFloor(floorId: String, changes: [String: HADashboardValue])
    case deleteFloor(floorId: String)
    case reorderFloors(floorIds: [String])

    // MARK: Labels and categories (`data/label/label_registry.ts`, `data/category_registry.ts`)

    case createLabel(values: [String: HADashboardValue])
    case updateLabel(labelId: String, changes: [String: HADashboardValue])
    case deleteLabel(labelId: String)
    case createCategory(scope: ConfigCategoryScope, values: [String: HADashboardValue])
    case updateCategory(scope: ConfigCategoryScope, categoryId: String, changes: [String: HADashboardValue])
    case deleteCategory(scope: ConfigCategoryScope, categoryId: String)

    // MARK: Tags, people and zones (`data/tag.ts`, `data/person.ts`, `data/zone.ts`, `data/core.ts`)

    /// `tag/create`, with the id written on the tag when the user chose one.
    case createTag(tagId: String?, values: [String: HADashboardValue])
    case updateTag(tagId: String, changes: [String: HADashboardValue])
    case deleteTag(tagId: String)
    case createPerson(values: [String: HADashboardValue])
    case updatePerson(personId: String, changes: [String: HADashboardValue])
    case deletePerson(personId: String)
    case createZone(values: [String: HADashboardValue])
    case updateZone(zoneId: String, changes: [String: HADashboardValue])
    case deleteZone(zoneId: String)
    /// Moves Home Assistant's own location or changes its radius (`config/core/update`).
    case updateHomeZone(latitude: Double, longitude: Double, radius: Double)

    // MARK: Users (`data/user.ts`, `data/auth.ts`)

    case createUser(name: String, groupIds: [String], isLocalOnly: Bool)
    case updateUser(userId: String, changes: [String: HADashboardValue])
    case deleteUser(userId: String)
    /// Gives a user a username and a password to log in with.
    case createCredentials(userId: String, username: String, password: String)
    case adminChangePassword(userId: String, password: String)
    case adminChangeUsername(userId: String, username: String)

    // MARK: Devices (`data/device/device_registry.ts`, `data/device/device_automation.ts`)

    case updateDevice(deviceId: String, changes: [String: HADashboardValue])
    /// Deletes a device its integration lets go of (`config/device_registry/remove`).
    case removeDevice(deviceId: String)
    case linkedDevices(deviceId: String)
    /// The triggers, conditions or actions a device offers automations.
    case deviceAutomations(RegistriesDeviceAutomationKind, deviceId: String)

    // MARK: Entities (`data/entity/entity_registry.ts`, `data/expose.ts`)

    /// An entity's registry entry in full (`config/entity_registry/get`).
    case entity(entityId: String)
    case updateEntity(entityId: String, changes: [String: HADashboardValue])
    case removeEntity(entityId: String)
    /// The entity ids the server would give entities today
    /// (`config/entity_registry/get_automatic_entity_ids`).
    case automaticEntityIds(entityIds: [String])
    /// Gives entities to voice assistants, or takes them back (`homeassistant/expose_entity`).
    case exposeEntities(assistants: [String], entityIds: [String], shouldExpose: Bool)

    // MARK: Integrations' entries (`data/config_entries.ts`, `data/diagnostics.ts`, `data/integration.ts`)

    case configEntry(entryId: String)
    /// Renames an entry or changes its system options (`config_entries/update`).
    case updateConfigEntry(entryId: String, changes: [String: HADashboardValue])
    /// `config_entries/disable` with `disabled_by: "user"`.
    case disableConfigEntry(entryId: String)
    /// `config_entries/disable` with `disabled_by: null`.
    case enableConfigEntry(entryId: String)
    /// `DELETE /api/config/config_entries/entry/<id>`.
    case deleteConfigEntry(entryId: String)
    /// `POST /api/config/config_entries/entry/<id>/reload`.
    case reloadConfigEntry(entryId: String)
    case subentries(entryId: String)
    case updateSubentry(entryId: String, subentryId: String, changes: [String: HADashboardValue])
    case deleteSubentry(entryId: String, subentryId: String)
    /// Which integrations hand out diagnostics, and for what (`diagnostics/list`).
    case diagnosticsHandlers
    case diagnosticsHandler(domain: String)
    /// Signs a path of the server so it can be opened without the user's token for a short while
    /// (`auth/sign_path`), as a diagnostics download is.
    case signPath(path: String)
    case manifest(integration: String)
    /// Which integrations log at which level (`logger/log_info`).
    case logInfo
    case setIntegrationLogLevel(integration: String, level: String, persistence: String)

    // MARK: Application credentials (`data/application_credential.ts`)

    case applicationCredentials
    /// The integrations that take application credentials, and what each says of them.
    case applicationCredentialsConfig
    case applicationCredentialsConfigEntry(entryId: String)
    case createApplicationCredential(domain: String, clientId: String, clientSecret: String, name: String?)
    case deleteApplicationCredential(id: String)

    // MARK: Helpers (`data/input_*.ts`, `data/counter.ts`, `data/timer.ts`, `data/schedule.ts`)

    case helpers(HelperDomain)
    case createHelper(HelperDomain, values: [String: HADashboardValue])
    case updateHelper(HelperDomain, id: String, changes: [String: HADashboardValue])
    case deleteHelper(HelperDomain, id: String)

    // MARK: Pictures (`data/image_upload.ts`)

    /// `POST /api/image/upload` with the picture as the `file` part of a multipart form.
    case uploadImage(data: Data, fileName: String, contentType: String)
    case deleteImage(imageId: String)

    /// The WebSocket command, `nil` for a request sent over REST.
    public var command: String? {
        switch self {
        case .createArea: "config/area_registry/create"
        case .updateArea: "config/area_registry/update"
        case .deleteArea: "config/area_registry/delete"
        case .reorderAreas: "config/area_registry/reorder"
        case .createFloor: "config/floor_registry/create"
        case .updateFloor: "config/floor_registry/update"
        case .deleteFloor: "config/floor_registry/delete"
        case .reorderFloors: "config/floor_registry/reorder"
        case .createLabel: "config/label_registry/create"
        case .updateLabel: "config/label_registry/update"
        case .deleteLabel: "config/label_registry/delete"
        case .createCategory: "config/category_registry/create"
        case .updateCategory: "config/category_registry/update"
        case .deleteCategory: "config/category_registry/delete"
        case .createTag: "tag/create"
        case .updateTag: "tag/update"
        case .deleteTag: "tag/delete"
        case .createPerson: "person/create"
        case .updatePerson: "person/update"
        case .deletePerson: "person/delete"
        case .createZone: "zone/create"
        case .updateZone: "zone/update"
        case .deleteZone: "zone/delete"
        case .updateHomeZone: "config/core/update"
        case .createUser: "config/auth/create"
        case .updateUser: "config/auth/update"
        case .deleteUser: "config/auth/delete"
        case .createCredentials: "config/auth_provider/homeassistant/create"
        case .adminChangePassword: "config/auth_provider/homeassistant/admin_change_password"
        case .adminChangeUsername: "config/auth_provider/homeassistant/admin_change_username"
        case .updateDevice: "config/device_registry/update"
        case .removeDevice: "config/device_registry/remove"
        case .linkedDevices: "config/device_registry/list_linked_devices"
        case let .deviceAutomations(kind, _): "device_automation/\(kind.rawValue)/list"
        case .entity: "config/entity_registry/get"
        case .updateEntity: "config/entity_registry/update"
        case .removeEntity: "config/entity_registry/remove"
        case .automaticEntityIds: "config/entity_registry/get_automatic_entity_ids"
        case .exposeEntities: "homeassistant/expose_entity"
        case .configEntry: "config_entries/get_single"
        case .updateConfigEntry: "config_entries/update"
        case .disableConfigEntry, .enableConfigEntry: "config_entries/disable"
        case .subentries: "config_entries/subentries/list"
        case .updateSubentry: "config_entries/subentries/update"
        case .deleteSubentry: "config_entries/subentries/delete"
        case .diagnosticsHandlers: "diagnostics/list"
        case .diagnosticsHandler: "diagnostics/get"
        case .signPath: "auth/sign_path"
        case .manifest: "manifest/get"
        case .logInfo: "logger/log_info"
        case .setIntegrationLogLevel: "logger/integration_log_level"
        case .applicationCredentials: "application_credentials/list"
        case .applicationCredentialsConfig: "application_credentials/config"
        case .applicationCredentialsConfigEntry: "application_credentials/config_entry"
        case .createApplicationCredential: "application_credentials/create"
        case .deleteApplicationCredential: "application_credentials/delete"
        case let .helpers(domain): "\(domain.rawValue)/list"
        case let .createHelper(domain, _): "\(domain.rawValue)/create"
        case let .updateHelper(domain, _, _): "\(domain.rawValue)/update"
        case let .deleteHelper(domain, _): "\(domain.rawValue)/delete"
        case .deleteImage: "image/delete"
        case .deleteConfigEntry, .reloadConfigEntry, .uploadImage: nil
        }
    }

    /// The method of a request sent over REST, `nil` for one sent over the WebSocket.
    public var method: RegistriesHTTPMethod? {
        switch self {
        case .deleteConfigEntry: .delete
        case .reloadConfigEntry, .uploadImage: .post
        default: nil
        }
    }

    /// The path under `/api/` of a request sent over REST, `nil` for one sent over the WebSocket.
    public var path: String? {
        switch self {
        case let .deleteConfigEntry(entryId): "config/config_entries/entry/\(entryId)"
        case let .reloadConfigEntry(entryId): "config/config_entries/entry/\(entryId)/reload"
        case .uploadImage: "image/upload"
        default: nil
        }
    }

    /// The fields a WebSocket command is sent with, besides its type. A REST request has none: the
    /// two about an entry say everything in their path, and a picture is sent as ``upload``.
    public var data: HADashboardValue {
        .object(fields)
    }

    /// The picture a request uploads, as the `file` part of a multipart form.
    public var upload: (data: Data, fileName: String, contentType: String)? {
        if case let .uploadImage(data, fileName, contentType) = self {
            return (data, fileName, contentType)
        }
        return nil
    }

    // One switch from a request to its fields: as long as the list of requests.
    // swiftlint:disable:next cyclomatic_complexity function_body_length
    private var fields: [String: HADashboardValue] {
        switch self {
        case let .createArea(values), let .createFloor(values), let .createLabel(values), let .createPerson(values),
             let .createZone(values):
            return values
        case let .updateArea(areaId, changes):
            return changes.merging(["area_id": .string(areaId)]) { _, id in id }
        case let .deleteArea(areaId):
            return ["area_id": .string(areaId)]
        case let .reorderAreas(areaIds):
            return ["area_ids": .array(areaIds.map(HADashboardValue.string))]
        case let .updateFloor(floorId, changes):
            return changes.merging(["floor_id": .string(floorId)]) { _, id in id }
        case let .deleteFloor(floorId):
            return ["floor_id": .string(floorId)]
        case let .reorderFloors(floorIds):
            return ["floor_ids": .array(floorIds.map(HADashboardValue.string))]
        case let .updateLabel(labelId, changes):
            return changes.merging(["label_id": .string(labelId)]) { _, id in id }
        case let .deleteLabel(labelId):
            return ["label_id": .string(labelId)]
        case let .createCategory(scope, values):
            return values.merging(["scope": .string(scope.rawValue)]) { _, scope in scope }
        case let .updateCategory(scope, categoryId, changes):
            return changes.merging(["scope": .string(scope.rawValue), "category_id": .string(categoryId)]) { $1 }
        case let .deleteCategory(scope, categoryId):
            return ["scope": .string(scope.rawValue), "category_id": .string(categoryId)]
        case let .createTag(tagId, values):
            guard let tagId else {
                return values
            }
            return values.merging(["tag_id": .string(tagId)]) { _, id in id }
        case let .updateTag(tagId, changes):
            return changes.merging(["tag_id": .string(tagId)]) { _, id in id }
        case let .deleteTag(tagId):
            return ["tag_id": .string(tagId)]
        case let .updatePerson(personId, changes):
            return changes.merging(["person_id": .string(personId)]) { _, id in id }
        case let .deletePerson(personId):
            return ["person_id": .string(personId)]
        case let .updateZone(zoneId, changes):
            return changes.merging(["zone_id": .string(zoneId)]) { _, id in id }
        case let .deleteZone(zoneId):
            return ["zone_id": .string(zoneId)]
        case let .updateHomeZone(latitude, longitude, radius):
            return ["latitude": .number(latitude), "longitude": .number(longitude), "radius": .number(radius)]
        case let .createUser(name, groupIds, isLocalOnly):
            return [
                "name": .string(name),
                "group_ids": .array(groupIds.map(HADashboardValue.string)),
                "local_only": .bool(isLocalOnly),
            ]
        case let .updateUser(userId, changes):
            return changes.merging(["user_id": .string(userId)]) { _, id in id }
        case let .deleteUser(userId):
            return ["user_id": .string(userId)]
        case let .createCredentials(userId, username, password):
            return ["user_id": .string(userId), "username": .string(username), "password": .string(password)]
        case let .adminChangePassword(userId, password):
            return ["user_id": .string(userId), "password": .string(password)]
        case let .adminChangeUsername(userId, username):
            return ["user_id": .string(userId), "username": .string(username)]
        case let .updateDevice(deviceId, changes):
            return changes.merging(["device_id": .string(deviceId)]) { _, id in id }
        case let .removeDevice(deviceId), let .linkedDevices(deviceId), let .deviceAutomations(_, deviceId):
            return ["device_id": .string(deviceId)]
        case let .entity(entityId), let .removeEntity(entityId):
            return ["entity_id": .string(entityId)]
        case let .updateEntity(entityId, changes):
            return changes.merging(["entity_id": .string(entityId)]) { _, id in id }
        case let .automaticEntityIds(entityIds):
            return ["entity_ids": .array(entityIds.map(HADashboardValue.string))]
        case let .exposeEntities(assistants, entityIds, shouldExpose):
            return [
                "assistants": .array(assistants.map(HADashboardValue.string)),
                "entity_ids": .array(entityIds.map(HADashboardValue.string)),
                "should_expose": .bool(shouldExpose),
            ]
        case let .configEntry(entryId), let .subentries(entryId):
            return ["entry_id": .string(entryId)]
        case let .updateConfigEntry(entryId, changes):
            return changes.merging(["entry_id": .string(entryId)]) { _, id in id }
        case let .disableConfigEntry(entryId):
            return ["entry_id": .string(entryId), "disabled_by": "user"]
        case let .enableConfigEntry(entryId):
            return ["entry_id": .string(entryId), "disabled_by": .null]
        case let .updateSubentry(entryId, subentryId, changes):
            return changes.merging(["entry_id": .string(entryId), "subentry_id": .string(subentryId)]) { $1 }
        case let .deleteSubentry(entryId, subentryId):
            return ["entry_id": .string(entryId), "subentry_id": .string(subentryId)]
        case let .diagnosticsHandler(domain):
            return ["domain": .string(domain)]
        case let .signPath(path):
            return ["path": .string(path)]
        case let .manifest(integration):
            return ["integration": .string(integration)]
        case let .setIntegrationLogLevel(integration, level, persistence):
            return ["integration": .string(integration), "level": .string(level), "persistence": .string(persistence)]
        case let .applicationCredentialsConfigEntry(entryId):
            return ["config_entry_id": .string(entryId)]
        case let .createApplicationCredential(domain, clientId, clientSecret, name):
            var fields: [String: HADashboardValue] = [
                "domain": .string(domain),
                "client_id": .string(clientId),
                "client_secret": .string(clientSecret),
            ]
            fields["name"] = name.map(HADashboardValue.string)
            return fields
        case let .deleteApplicationCredential(id):
            return ["application_credentials_id": .string(id)]
        case let .createHelper(_, values):
            return values
        case let .updateHelper(domain, id, changes):
            return changes.merging(["\(domain.rawValue)_id": .string(id)]) { _, id in id }
        case let .deleteHelper(domain, id):
            return ["\(domain.rawValue)_id": .string(id)]
        case let .deleteImage(imageId):
            return ["image_id": .string(imageId)]
        case .diagnosticsHandlers, .logInfo, .applicationCredentials, .applicationCredentialsConfig, .helpers,
             .deleteConfigEntry, .reloadConfigEntry, .uploadImage:
            return [:]
        }
    }

    /// Whether the request changes something on the server, so is not sent again on its own.
    public var changesServer: Bool {
        switch self {
        case .linkedDevices, .deviceAutomations, .entity, .automaticEntityIds, .configEntry, .subentries,
             .diagnosticsHandlers, .diagnosticsHandler, .signPath, .manifest, .logInfo, .applicationCredentials,
             .applicationCredentialsConfig, .applicationCredentialsConfigEntry, .helpers:
            false
        default:
            true
        }
    }

    /// Whether what the request does cannot be taken back, or can lock somebody out: the pages ask
    /// before sending it, as the frontend does.
    public var isDestructive: Bool {
        switch self {
        case .deleteArea, .deleteFloor, .deleteLabel, .deleteCategory, .deleteTag, .deletePerson, .deleteZone,
             .deleteUser, .adminChangePassword, .adminChangeUsername, .removeDevice, .removeEntity,
             .disableConfigEntry, .deleteConfigEntry, .deleteSubentry, .deleteApplicationCredential,
             .deleteHelper, .deleteImage:
            true
        case let .updateUser(_, changes):
            // Deactivating a user or taking their administrator rights away locks them out.
            changes["is_active"] == .bool(false) || changes["group_ids"] != nil
        default:
            false
        }
    }

    /// Whether the server only takes the request from an administrator. Everything here but
    /// signing a path and uploading a picture, which users do for their own, is: the frontend's
    /// settings are administrators' own.
    public var isAdminOnly: Bool {
        switch self {
        case .signPath, .uploadImage: false
        default: true
        }
    }

    /// The path of the diagnostics of an integration's entry, or of one of its devices, to sign
    /// (``signPath(path:)``) and open: `getConfigEntryDiagnosticsDownloadUrl`,
    /// `getDeviceDiagnosticsDownloadUrl`.
    public static func diagnosticsPath(entryId: String, deviceId: String? = nil) -> String {
        let entry = "/api/diagnostics/config_entry/\(entryId)"
        return deviceId.map { "\(entry)/device/\($0)" } ?? entry
    }
}
