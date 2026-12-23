import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// What the dashboards slice sends the server, command by command, as the frontend's `src/data`
/// files send it.
struct DashboardsServerRequestTests {
    private let draft = DashboardDraft(
        title: "Rooms",
        icon: "mdi:floor-plan",
        urlPath: "dashboard-rooms",
        requiresAdmin: true,
        showsInSidebar: false
    )

    // MARK: - Dashboards (`data/lovelace/dashboard.ts`, `data/lovelace/config/types.ts`, `data/panel.ts`)

    @Test func dashboardsAreListedMadeChangedAndDeleted() {
        #expect(DashboardsServerRequest.dashboards.message == ["type": "lovelace/dashboards/list"])
        #expect(DashboardsServerRequest.panels.message == ["type": "get_panels"])
        #expect(DashboardsServerRequest.createDashboard(draft).message == [
            "type": "lovelace/dashboards/create",
            "require_admin": true,
            "show_in_sidebar": false,
            "icon": "mdi:floor-plan",
            "title": "Rooms",
            "url_path": "dashboard-rooms",
            "mode": "storage",
        ])
        #expect(DashboardsServerRequest.updateDashboard(id: "rooms", draft).message == [
            "type": "lovelace/dashboards/update",
            "dashboard_id": "rooms",
            "require_admin": true,
            "show_in_sidebar": false,
            "icon": "mdi:floor-plan",
            "title": "Rooms",
        ])
        #expect(DashboardsServerRequest.deleteDashboard(id: "rooms").message == [
            "type": "lovelace/dashboards/delete", "dashboard_id": "rooms",
        ])
    }

    @Test func anEmptyIconIsLeftOut() {
        var withoutIcon = draft
        withoutIcon.icon = ""
        #expect(DashboardsServerRequest.updateDashboard(id: "rooms", withoutIcon).data == [
            "dashboard_id": "rooms", "require_admin": true, "show_in_sidebar": false, "title": "Rooms",
        ])
    }

    @Test func aDashboardsConfigurationIsReadAndStoredWhole() {
        #expect(DashboardsServerRequest.dashboardConfig(urlPath: "rooms", force: false).message == [
            "type": "lovelace/config", "url_path": "rooms", "force": false,
        ])
        // A `null` is sent as one: the value's own literal would leave it out, so it is spelled out.
        #expect(DashboardsServerRequest.dashboardConfig(urlPath: nil, force: true).message == .object([
            "type": "lovelace/config", "url_path": .null, "force": true,
        ]))
        let overview = DashboardsServerRequest.dashboardConfig(urlPath: nil, force: true).message
        #expect(overview.objectValue?["url_path"] == .some(.null))
        #expect(DashboardsServerRequest.saveDashboardConfig(urlPath: nil, config: ["views": []]).message == .object([
            "type": "lovelace/config/save", "url_path": .null, "config": ["views": []],
        ]))
        #expect(DashboardsServerRequest.saveDashboardConfig(urlPath: "rooms", config: ["views": []]).message == [
            "type": "lovelace/config/save", "url_path": "rooms", "config": ["views": []],
        ])
        #expect(DashboardsServerRequest.deleteDashboardConfig(urlPath: nil).message == .object([
            "type": "lovelace/config/delete", "url_path": .null,
        ]))
    }

    @Test func aPanelIsChangedByItsAddress() {
        let rename = DashboardsServerRequest.updatePanel(urlPath: "light", PanelUpdates(title: .some("Lamps")))
        #expect(rename.message == ["type": "frontend/update_panel", "url_path": "light", "title": "Lamps"])
        // Resetting sends every field as `null`, spelled out so none is left out.
        let reset = DashboardsServerRequest.updatePanel(urlPath: "light", .reset).message
        #expect(reset == .object([
            "type": "frontend/update_panel", "url_path": "light", "title": .null, "icon": .null,
            "require_admin": .null, "show_in_sidebar": .null,
        ]))
        #expect(reset.objectValue?.count == 6)
    }

    // MARK: - What the frontend keeps (`data/frontend.ts`)

    @Test func whatIsKeptForEveryoneAndForTheUserIsReadAndSavedByKey() {
        #expect(
            DashboardsServerRequest.systemData(.core).message == ["type": "frontend/get_system_data", "key": "core"]
        )
        #expect(DashboardsServerRequest.saveSystemData(.core, ["default_panel": "map"]).message == [
            "type": "frontend/set_system_data", "key": "core", "value": ["default_panel": "map"],
        ])
        #expect(
            DashboardsServerRequest.userData(.sidebar).message == ["type": "frontend/get_user_data", "key": "sidebar"]
        )
        #expect(DashboardsServerRequest.saveUserData(.sidebar, ["panelOrder": ["map"], "hiddenPanels": []]).message == [
            "type": "frontend/set_user_data", "key": "sidebar", "value": ["panelOrder": ["map"], "hiddenPanels": []],
        ])
    }

    // MARK: - Resources (`data/lovelace/resource.ts`)

    @Test func resourcesAreListedMadeChangedAndDeleted() {
        #expect(DashboardsServerRequest.lovelaceInfo.message == ["type": "lovelace/info"])
        #expect(DashboardsServerRequest.resources.message == ["type": "lovelace/resources"])
        #expect(DashboardsServerRequest.createResource(type: .module, url: "/local/card.js").message == [
            "type": "lovelace/resources/create", "res_type": "module", "url": "/local/card.js",
        ])
        #expect(DashboardsServerRequest.updateResource(id: "a1", type: .css, url: "/local/a.css").message == [
            "type": "lovelace/resources/update", "resource_id": "a1", "res_type": "css", "url": "/local/a.css",
        ])
        #expect(DashboardsServerRequest.deleteResource(id: "a1").message == [
            "type": "lovelace/resources/delete", "resource_id": "a1",
        ])
    }

    // MARK: - Multi-factor authentication (`panels/profile/dialog-ha-mfa-module-setup-flow.ts`)

    @Test func aModuleIsSetUpStepByStepAndDisabledByItsId() {
        #expect(DashboardsServerRequest.startMFASetup(moduleId: "totp").message == [
            "type": "auth/setup_mfa", "mfa_module_id": "totp",
        ])
        #expect(DashboardsServerRequest.submitMFASetup(flowId: "abc", userInput: ["code": "123456"]).message == [
            "type": "auth/setup_mfa", "flow_id": "abc", "user_input": ["code": "123456"],
        ])
        #expect(DashboardsServerRequest.disableMFA(moduleId: "totp").message == [
            "type": "auth/depose_mfa", "mfa_module_id": "totp",
        ])
    }

    // MARK: - Energy (`data/energy.ts`, `data/recorder.ts`)

    @Test func theEnergyConfigurationIsReadCheckedAndSavedInParts() {
        #expect(DashboardsServerRequest.energyPreferences.message == ["type": "energy/get_prefs"])
        #expect(DashboardsServerRequest.energyInfo.message == ["type": "energy/info"])
        #expect(DashboardsServerRequest.validateEnergy.message == ["type": "energy/validate"])
        #expect(DashboardsServerRequest.saveEnergyPreferences(["device_consumption": []]).message == [
            "type": "energy/save_prefs", "device_consumption": [],
        ])
        #expect(DashboardsServerRequest.statisticIds(type: .sum).message == [
            "type": "recorder/list_statistic_ids", "statistic_type": "sum",
        ])
        // No kind asked for is no field at all: the server refuses a `null` there.
        #expect(DashboardsServerRequest.statisticIds(type: nil).message == [
            "type": "recorder/list_statistic_ids",
        ])
        #expect(DashboardsServerRequest.statisticsMetadata(ids: ["sensor.a", "sensor.b"]).message == [
            "type": "recorder/get_statistics_metadata", "statistic_ids": ["sensor.a", "sensor.b"],
        ])
        #expect(DashboardsServerRequest.configEntries(domain: "forecast_solar", types: ["service"]).message == [
            "type": "config_entries/get", "type_filter": ["service"], "domain": "forecast_solar",
        ])
    }

    // MARK: - Entity details (`data/entity/entity_registry.ts`, `data/vacuum.ts`)

    @Test func anEntitysOptionsAreSavedUnderTheirDomain() {
        let request = DashboardsServerRequest.updateEntityOptions(
            entityId: "light.desk",
            domain: "light",
            options: ["favorite_colors": [["color_temp_kelvin": 2700]]]
        )
        #expect(request.message == [
            "type": "config/entity_registry/update",
            "entity_id": "light.desk",
            "options_domain": "light",
            "options": ["favorite_colors": [["color_temp_kelvin": 2700]]],
        ])
        #expect(DashboardsServerRequest.entityRegistryEntry(entityId: "light.desk").message == [
            "type": "config/entity_registry/get", "entity_id": "light.desk",
        ])
        #expect(DashboardsServerRequest.vacuumSegments(entityId: "vacuum.robot").message == [
            "type": "vacuum/get_segments", "entity_id": "vacuum.robot",
        ])
    }

    // MARK: - What a request does

    private var all: [DashboardsServerRequest] {
        [
            .dashboards, .panels, .createDashboard(draft), .updateDashboard(id: "a", draft), .deleteDashboard(id: "a"),
            .dashboardConfig(urlPath: nil, force: false), .saveDashboardConfig(urlPath: nil, config: [:]),
            .deleteDashboardConfig(urlPath: nil),
            .updatePanel(urlPath: "light", .reset), .systemData(.core), .saveSystemData(.core, [:]), .lovelaceInfo,
            .resources, .createResource(type: .css, url: "a"), .updateResource(id: "a", type: .css, url: "a"),
            .deleteResource(id: "a"), .userData(.sidebar), .saveUserData(.sidebar, [:]),
            .startMFASetup(moduleId: "totp"), .submitMFASetup(flowId: "a", userInput: [:]),
            .disableMFA(moduleId: "totp"), .energyPreferences, .saveEnergyPreferences([:]), .energyInfo,
            .validateEnergy, .statisticIds(type: nil), .statisticsMetadata(ids: []),
            .configEntries(domain: "a", types: []),
            .updateEntityOptions(entityId: "a", domain: "light", options: [:]), .entityRegistryEntry(entityId: "a"),
            .vacuumSegments(entityId: "a"),
        ]
    }

    @Test func readingChangesNothingAndTheRestDoes() {
        #expect(all.filter { !$0.changesServer }.map(\.command) == [
            "lovelace/dashboards/list", "get_panels", "lovelace/config", "frontend/get_system_data", "lovelace/info",
            "lovelace/resources", "frontend/get_user_data", "energy/get_prefs", "energy/info", "energy/validate",
            "recorder/list_statistic_ids", "recorder/get_statistics_metadata", "config_entries/get",
            "config/entity_registry/get", "vacuum/get_segments",
        ])
        #expect(all.filter(\.changesServer).map(\.command) == [
            "lovelace/dashboards/create", "lovelace/dashboards/update", "lovelace/dashboards/delete",
            "lovelace/config/save", "lovelace/config/delete",
            "frontend/update_panel", "frontend/set_system_data", "lovelace/resources/create",
            "lovelace/resources/update", "lovelace/resources/delete", "frontend/set_user_data", "auth/setup_mfa",
            "auth/setup_mfa", "auth/depose_mfa", "energy/save_prefs", "config/entity_registry/update",
        ])
    }

    @Test func whatCannotBeTakenBackIsMarked() {
        #expect(all.filter(\.isDestructive).map(\.command) == [
            "lovelace/dashboards/delete", "lovelace/resources/delete", "auth/depose_mfa",
        ])
        // Nothing that only reads is destructive.
        #expect(all.filter { $0.isDestructive && !$0.changesServer }.isEmpty)
    }

    @Test func whatOnlyAnAdministratorMayAskIsMarked() {
        #expect(all.filter(\.requiresAdmin).map(\.command) == [
            "lovelace/dashboards/create", "lovelace/dashboards/update", "lovelace/dashboards/delete",
            "lovelace/config/save", "lovelace/config/delete",
            "frontend/update_panel", "frontend/set_system_data", "lovelace/resources/create",
            "lovelace/resources/update", "lovelace/resources/delete", "energy/save_prefs", "energy/validate",
            "config_entries/get", "config/entity_registry/update", "config/entity_registry/get",
        ])
    }
}
