import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// Every request is the command the frontend sends (`src/data/*.ts`), with its fields.
struct RegistriesServerRequestTests {
    private struct Expectation {
        let request: RegistriesServerRequest
        let command: String
        let data: HADashboardValue
    }

    // One row per call of the frontend: as long as the list of them.
    // swiftlint:disable:next function_body_length
    private static func expectations() -> [Expectation] {
        let values: [String: HADashboardValue] = ["name": "Kitchen"]
        return [
            Expectation(
                request: .createArea(values: values),
                command: "config/area_registry/create",
                data: ["name": "Kitchen"]
            ),
            Expectation(
                request: .updateArea(areaId: "kitchen", changes: values),
                command: "config/area_registry/update",
                data: ["area_id": "kitchen", "name": "Kitchen"]
            ),
            Expectation(
                request: .deleteArea(areaId: "kitchen"),
                command: "config/area_registry/delete",
                data: ["area_id": "kitchen"]
            ),
            Expectation(
                request: .reorderAreas(areaIds: ["a", "b"]),
                command: "config/area_registry/reorder",
                data: ["area_ids": ["a", "b"]]
            ),
            Expectation(
                request: .createFloor(values: values),
                command: "config/floor_registry/create",
                data: ["name": "Kitchen"]
            ),
            Expectation(
                request: .updateFloor(floorId: "ground", changes: values),
                command: "config/floor_registry/update",
                data: ["floor_id": "ground", "name": "Kitchen"]
            ),
            Expectation(
                request: .deleteFloor(floorId: "ground"),
                command: "config/floor_registry/delete",
                data: ["floor_id": "ground"]
            ),
            Expectation(
                request: .reorderFloors(floorIds: ["a", "b"]),
                command: "config/floor_registry/reorder",
                data: ["floor_ids": ["a", "b"]]
            ),
            Expectation(
                request: .createLabel(values: values),
                command: "config/label_registry/create",
                data: ["name": "Kitchen"]
            ),
            Expectation(
                request: .updateLabel(labelId: "l", changes: values),
                command: "config/label_registry/update",
                data: ["label_id": "l", "name": "Kitchen"]
            ),
            Expectation(
                request: .deleteLabel(labelId: "l"),
                command: "config/label_registry/delete",
                data: ["label_id": "l"]
            ),
            Expectation(
                request: .createCategory(scope: .automation, values: values),
                command: "config/category_registry/create",
                data: ["scope": "automation", "name": "Kitchen"]
            ),
            Expectation(
                request: .updateCategory(scope: .helpers, categoryId: "c", changes: values),
                command: "config/category_registry/update",
                data: ["scope": "helpers", "category_id": "c", "name": "Kitchen"]
            ),
            Expectation(
                request: .deleteCategory(scope: .script, categoryId: "c"),
                command: "config/category_registry/delete",
                data: ["scope": "script", "category_id": "c"]
            ),
            Expectation(
                request: .createTag(tagId: nil, values: values),
                command: "tag/create",
                data: ["name": "Kitchen"]
            ),
            Expectation(
                request: .createTag(tagId: "abc", values: values),
                command: "tag/create",
                data: ["tag_id": "abc", "name": "Kitchen"]
            ),
            Expectation(
                request: .updateTag(tagId: "abc", changes: values),
                command: "tag/update",
                data: ["tag_id": "abc", "name": "Kitchen"]
            ),
            Expectation(request: .deleteTag(tagId: "abc"), command: "tag/delete", data: ["tag_id": "abc"]),
            Expectation(request: .createPerson(values: values), command: "person/create", data: ["name": "Kitchen"]),
            Expectation(
                request: .updatePerson(personId: "p", changes: values),
                command: "person/update",
                data: ["person_id": "p", "name": "Kitchen"]
            ),
            Expectation(request: .deletePerson(personId: "p"), command: "person/delete", data: ["person_id": "p"]),
            Expectation(request: .createZone(values: values), command: "zone/create", data: ["name": "Kitchen"]),
            Expectation(
                request: .updateZone(zoneId: "z", changes: values),
                command: "zone/update",
                data: ["zone_id": "z", "name": "Kitchen"]
            ),
            Expectation(request: .deleteZone(zoneId: "z"), command: "zone/delete", data: ["zone_id": "z"]),
            Expectation(
                request: .updateHomeZone(latitude: 52.5, longitude: 4.5, radius: 120),
                command: "config/core/update",
                data: ["latitude": 52.5, "longitude": 4.5, "radius": 120]
            ),
            Expectation(
                request: .createUser(name: "Anne", groupIds: ["system-users"], isLocalOnly: true),
                command: "config/auth/create",
                data: ["name": "Anne", "group_ids": ["system-users"], "local_only": true]
            ),
            Expectation(
                request: .updateUser(userId: "u", changes: ["is_active": false]),
                command: "config/auth/update",
                data: ["user_id": "u", "is_active": false]
            ),
            Expectation(request: .deleteUser(userId: "u"), command: "config/auth/delete", data: ["user_id": "u"]),
            Expectation(
                request: .createCredentials(userId: "u", username: "anne", password: "secret"),
                command: "config/auth_provider/homeassistant/create",
                data: ["user_id": "u", "username": "anne", "password": "secret"]
            ),
            Expectation(
                request: .adminChangePassword(userId: "u", password: "secret"),
                command: "config/auth_provider/homeassistant/admin_change_password",
                data: ["user_id": "u", "password": "secret"]
            ),
            Expectation(
                request: .adminChangeUsername(userId: "u", username: "anne"),
                command: "config/auth_provider/homeassistant/admin_change_username",
                data: ["user_id": "u", "username": "anne"]
            ),
            Expectation(
                request: .updateDevice(deviceId: "d", changes: ["area_id": "kitchen"]),
                command: "config/device_registry/update",
                data: ["device_id": "d", "area_id": "kitchen"]
            ),
            Expectation(
                request: .removeDevice(deviceId: "d"),
                command: "config/device_registry/remove",
                data: ["device_id": "d"]
            ),
            Expectation(
                request: .linkedDevices(deviceId: "d"),
                command: "config/device_registry/list_linked_devices",
                data: ["device_id": "d"]
            ),
            Expectation(
                request: .deviceAutomations(.trigger, deviceId: "d"),
                command: "device_automation/trigger/list",
                data: ["device_id": "d"]
            ),
            Expectation(
                request: .deviceAutomations(.condition, deviceId: "d"),
                command: "device_automation/condition/list",
                data: ["device_id": "d"]
            ),
            Expectation(
                request: .deviceAutomations(.action, deviceId: "d"),
                command: "device_automation/action/list",
                data: ["device_id": "d"]
            ),
            Expectation(
                request: .entity(entityId: "light.a"),
                command: "config/entity_registry/get",
                data: ["entity_id": "light.a"]
            ),
            Expectation(
                request: .updateEntity(entityId: "light.a", changes: ["name": .null]),
                command: "config/entity_registry/update",
                data: .object(["entity_id": "light.a", "name": .null])
            ),
            Expectation(
                request: .removeEntity(entityId: "light.a"),
                command: "config/entity_registry/remove",
                data: ["entity_id": "light.a"]
            ),
            Expectation(
                request: .automaticEntityIds(entityIds: ["light.a"]),
                command: "config/entity_registry/get_automatic_entity_ids",
                data: ["entity_ids": ["light.a"]]
            ),
            Expectation(
                request: .exposeEntities(assistants: ["conversation"], entityIds: ["light.a"], shouldExpose: true),
                command: "homeassistant/expose_entity",
                data: ["assistants": ["conversation"], "entity_ids": ["light.a"], "should_expose": true]
            ),
            Expectation(
                request: .configEntry(entryId: "e"),
                command: "config_entries/get_single",
                data: ["entry_id": "e"]
            ),
            Expectation(
                request: .updateConfigEntry(entryId: "e", changes: ["title": "Hue"]),
                command: "config_entries/update",
                data: ["entry_id": "e", "title": "Hue"]
            ),
            Expectation(
                request: .disableConfigEntry(entryId: "e"),
                command: "config_entries/disable",
                data: ["entry_id": "e", "disabled_by": "user"]
            ),
            Expectation(
                request: .enableConfigEntry(entryId: "e"),
                command: "config_entries/disable",
                data: .object(["entry_id": "e", "disabled_by": .null])
            ),
            Expectation(
                request: .subentries(entryId: "e"),
                command: "config_entries/subentries/list",
                data: ["entry_id": "e"]
            ),
            Expectation(
                request: .updateSubentry(entryId: "e", subentryId: "s", changes: ["title": "Hue"]),
                command: "config_entries/subentries/update",
                data: ["entry_id": "e", "subentry_id": "s", "title": "Hue"]
            ),
            Expectation(
                request: .deleteSubentry(entryId: "e", subentryId: "s"),
                command: "config_entries/subentries/delete",
                data: ["entry_id": "e", "subentry_id": "s"]
            ),
            Expectation(request: .diagnosticsHandlers, command: "diagnostics/list", data: [:]),
            Expectation(
                request: .diagnosticsHandler(domain: "hue"),
                command: "diagnostics/get",
                data: ["domain": "hue"]
            ),
            Expectation(request: .signPath(path: "/api/x"), command: "auth/sign_path", data: ["path": "/api/x"]),
            Expectation(request: .manifest(integration: "hue"), command: "manifest/get", data: ["integration": "hue"]),
            Expectation(request: .logInfo, command: "logger/log_info", data: [:]),
            Expectation(
                request: .setIntegrationLogLevel(integration: "hue", level: "DEBUG", persistence: "once"),
                command: "logger/integration_log_level",
                data: ["integration": "hue", "level": "DEBUG", "persistence": "once"]
            ),
            Expectation(request: .applicationCredentials, command: "application_credentials/list", data: [:]),
            Expectation(request: .applicationCredentialsConfig, command: "application_credentials/config", data: [:]),
            Expectation(
                request: .applicationCredentialsConfigEntry(entryId: "e"),
                command: "application_credentials/config_entry",
                data: ["config_entry_id": "e"]
            ),
            Expectation(
                request: .createApplicationCredential(domain: "spotify", clientId: "id", clientSecret: "secret", name: "Mine"),
                command: "application_credentials/create",
                data: ["domain": "spotify", "client_id": "id", "client_secret": "secret", "name": "Mine"]
            ),
            Expectation(
                request: .createApplicationCredential(domain: "spotify", clientId: "id", clientSecret: "secret", name: nil),
                command: "application_credentials/create",
                data: ["domain": "spotify", "client_id": "id", "client_secret": "secret"]
            ),
            Expectation(
                request: .deleteApplicationCredential(id: "c"),
                command: "application_credentials/delete",
                data: ["application_credentials_id": "c"]
            ),
            Expectation(request: .helpers(.inputBoolean), command: "input_boolean/list", data: [:]),
            Expectation(
                request: .createHelper(.counter, values: values),
                command: "counter/create",
                data: ["name": "Kitchen"]
            ),
            Expectation(
                request: .updateHelper(.inputNumber, id: "h", changes: values),
                command: "input_number/update",
                data: ["input_number_id": "h", "name": "Kitchen"]
            ),
            Expectation(request: .deleteHelper(.timer, id: "h"), command: "timer/delete", data: ["timer_id": "h"]),
            Expectation(request: .deleteImage(imageId: "i"), command: "image/delete", data: ["image_id": "i"]),
        ]
    }

    @Test func everyWebSocketRequestIsTheFrontendsCommandWithItsFields() {
        for expectation in Self.expectations() {
            #expect(expectation.request.command == expectation.command, "\(expectation.request)")
            #expect(expectation.request.data == expectation.data, "\(expectation.request)")
            #expect(expectation.request.method == nil)
            #expect(expectation.request.path == nil)
        }
    }

    @Test func entriesAreDeletedAndReloadedOverREST() {
        let delete = RegistriesServerRequest.deleteConfigEntry(entryId: "abc")
        #expect(delete.command == nil)
        #expect(delete.method == .delete)
        #expect(delete.path == "config/config_entries/entry/abc")
        #expect(delete.data == [:])

        let reload = RegistriesServerRequest.reloadConfigEntry(entryId: "abc")
        #expect(reload.command == nil)
        #expect(reload.method == .post)
        #expect(reload.path == "config/config_entries/entry/abc/reload")
    }

    @Test func aPictureIsUploadedAsAFile() {
        let request = RegistriesServerRequest.uploadImage(data: Data([1, 2]), fileName: "a.png", contentType: "image/png")
        #expect(request.command == nil)
        #expect(request.method == .post)
        #expect(request.path == "image/upload")
        #expect(request.upload?.fileName == "a.png")
        #expect(request.upload?.contentType == "image/png")
        #expect(request.upload?.data == Data([1, 2]))
        #expect(RegistriesServerRequest.deleteArea(areaId: "a").upload == nil)
    }

    @Test func readsDoNotChangeTheServerAndEverythingElseDoes() {
        let reads: [RegistriesServerRequest] = [
            .linkedDevices(deviceId: "d"), .deviceAutomations(.trigger, deviceId: "d"),
            .deviceAutomations(.condition, deviceId: "d"), .deviceAutomations(.action, deviceId: "d"),
            .helpers(.inputBoolean), .entity(entityId: "e"),
            .automaticEntityIds(entityIds: []), .configEntry(entryId: "e"), .subentries(entryId: "e"),
            .diagnosticsHandlers, .diagnosticsHandler(domain: "hue"), .signPath(path: "/"), .manifest(integration: "hue"),
            .logInfo, .applicationCredentials, .applicationCredentialsConfig,
            .applicationCredentialsConfigEntry(entryId: "e"), .helpers(.timer),
        ]
        for request in reads {
            #expect(!request.changesServer, "\(request)")
            #expect(!request.isDestructive, "\(request)")
        }
        let readCommands = Set(reads.compactMap(\.command))
        for expectation in Self.expectations() {
            #expect(
                expectation.request.changesServer == !readCommands.contains(expectation.command),
                "\(expectation.request)"
            )
        }
        #expect(RegistriesServerRequest.deleteConfigEntry(entryId: "e").changesServer)
        #expect(RegistriesServerRequest.reloadConfigEntry(entryId: "e").changesServer)
    }

    @Test func whatDeletesOrLocksOutIsDestructive() {
        let destructive: [RegistriesServerRequest] = [
            .deleteArea(areaId: "a"), .deleteFloor(floorId: "f"), .deleteLabel(labelId: "l"),
            .deleteCategory(scope: .scene, categoryId: "c"), .deleteTag(tagId: "t"), .deletePerson(personId: "p"),
            .deleteZone(zoneId: "z"), .deleteUser(userId: "u"), .adminChangePassword(userId: "u", password: "p"),
            .adminChangeUsername(userId: "u", username: "n"), .removeDevice(deviceId: "d"),
            .removeEntity(entityId: "e"), .disableConfigEntry(entryId: "e"), .deleteConfigEntry(entryId: "e"),
            .deleteSubentry(entryId: "e", subentryId: "s"), .deleteApplicationCredential(id: "c"),
            .deleteHelper(.counter, id: "h"), .deleteImage(imageId: "i"),
            .updateUser(userId: "u", changes: ["is_active": false]),
            .updateUser(userId: "u", changes: ["group_ids": ["system-users"]]),
        ]
        for request in destructive {
            #expect(request.isDestructive, "\(request)")
        }
        let harmless: [RegistriesServerRequest] = [
            .createArea(values: [:]), .updateArea(areaId: "a", changes: [:]), .updateUser(userId: "u", changes: ["name": "A"]),
            .enableConfigEntry(entryId: "e"), .reloadConfigEntry(entryId: "e"), .createUser(name: "A", groupIds: [], isLocalOnly: false),
            .updateHomeZone(latitude: 0, longitude: 0, radius: 100),
        ]
        for request in harmless {
            #expect(!request.isDestructive, "\(request)")
        }
    }

    /// Every user signs paths, and uploads the picture of their own profile.
    @Test func onlySigningAPathAndUploadingAPictureAreOpenToEveryUser() {
        #expect(!RegistriesServerRequest.signPath(path: "/").isAdminOnly)
        for expectation in Self.expectations() {
            switch expectation.request {
            case .signPath, .uploadImage: #expect(!expectation.request.isAdminOnly, "\(expectation.request)")
            default: #expect(expectation.request.isAdminOnly, "\(expectation.request)")
            }
        }
    }

    @Test func diagnosticsPathsAreTheFrontends() {
        #expect(RegistriesServerRequest.diagnosticsPath(entryId: "abc") == "/api/diagnostics/config_entry/abc")
        #expect(
            RegistriesServerRequest.diagnosticsPath(entryId: "abc", deviceId: "dev")
                == "/api/diagnostics/config_entry/abc/device/dev"
        )
    }

    @Test func vocabulariesKeepTheServersWords() {
        #expect(RegistriesHTTPMethod.allCases.map(\.rawValue) == ["POST", "DELETE"])
        #expect(RegistriesDeviceAutomationKind.allCases.map(\.rawValue) == ["trigger", "condition", "action"])
        #expect(RegistriesThemeColor.palette.map(\.rawValue) == [
            "primary", "accent", "red", "pink", "purple", "deep-purple", "indigo", "blue", "light-blue", "cyan", "teal",
            "green", "light-green", "lime", "yellow", "amber", "orange", "deep-orange", "brown", "light-grey", "grey",
            "dark-grey", "blue-grey", "black", "white",
        ])
        #expect(RegistriesThemeColor(rawValue: "#ff0000") == nil)
        #expect(RegistriesThemeColor.palette.allSatisfy { !$0.englishName.isEmpty })
    }
}
