import HADashboardRuntimeKit
import Testing

/// Each request of the core's pages against what the frontend sends (`data/system_log.ts`,
/// `data/error_log.ts`, `data/hassio/supervisor.ts`, `data/hassio/addon.ts`, `data/core.ts`,
/// `dialogs/restart/show-restart-confirmation.ts`, `data/hassio/host.ts`).
@Suite
struct SystemPagesCoreRequestTests {
    @Test
    func coreConfigIsGetConfig() {
        let call = SystemPagesServerRequest.coreConfig.call
        #expect(call == .read("get_config"))
        #expect(!SystemPagesServerRequest.coreConfig.changesServer)
    }

    @Test
    func systemLogIsListed() {
        #expect(SystemPagesServerRequest.systemLog.call == .read("system_log/list"))
    }

    @Test
    func clearingTheSystemLogIsItsAction() {
        let request = SystemPagesServerRequest.clearSystemLog
        #expect(request.call.transport == .webSocket(type: "call_service"))
        #expect(request.call.fields == ["domain": "system_log", "service": "clear"])
        #expect(request.changesServer)
        #expect(!request.isDestructive)
        #expect(request.call.key == "call_service system_log.clear")
    }

    @Test
    func errorLogIsTextOverREST() {
        let call = SystemPagesServerRequest.errorLog.call
        #expect(call.transport == .rest(method: .get, path: "/api/error_log"))
        #expect(call.answersText)
        #expect(!call.changesServer)
    }

    @Test
    func supervisorLogNamesTheProviderTheLinesAndTheStartup() {
        let current = SystemPagesServerRequest.supervisorLog(provider: "supervisor", lines: 100, boot: 0).call
        #expect(current.transport == .rest(method: .get, path: "/api/hassio/supervisor/logs?lines=100"))
        #expect(current.answersText)
        #expect(current.key == "GET /api/hassio/supervisor/logs")
        let earlier = SystemPagesServerRequest.supervisorLog(provider: "host", lines: 500, boot: -1).call
        #expect(earlier.transport == .rest(method: .get, path: "/api/hassio/host/logs/boots/-1?lines=500"))
        // An app's slug has an underscore: its logs are under `addons/`.
        let app = SystemPagesServerRequest.supervisorLog(provider: "core_mosquitto", lines: 100, boot: 0).call
        #expect(app.transport == .rest(method: .get, path: "/api/hassio/addons/core_mosquitto/logs?lines=100"))
    }

    @Test
    func installedAppsAreTheSupervisorsAddons() {
        let call = SystemPagesServerRequest.installedApps.call
        #expect(call.transport == .webSocket(type: "supervisor/api"))
        #expect(call.fields == ["endpoint": "/addons", "method": "get"])
        #expect(!call.changesServer)
    }

    @Test
    func updatingTheCoreConfigSendsOnlyWhatChanged() {
        let update = CoreConfigUpdate(locationName: "Home", unitSystem: .usCustomary, updateUnits: true)
        let request = SystemPagesServerRequest.updateCoreConfig(update)
        #expect(request.call.transport == .webSocket(type: "config/core/update"))
        #expect(request.call.fields == ["location_name": "Home", "unit_system": "us_customary", "update_units": true])
        #expect(request.changesServer)
        #expect(!request.isDestructive)
    }

    @Test
    func updatingTheCoreConfigNamesEveryField() {
        let update = CoreConfigUpdate(
            locationName: "Home",
            latitude: 52.37,
            longitude: 4.89,
            elevation: 4,
            radius: 100,
            unitSystem: .metric,
            timeZone: "Europe/Amsterdam",
            currency: "EUR",
            country: "NL",
            language: "nl"
        )
        #expect(update.value == [
            "location_name": "Home",
            "latitude": 52.37,
            "longitude": 4.89,
            "elevation": 4,
            "radius": 100,
            "unit_system": "metric",
            "time_zone": "Europe/Amsterdam",
            "currency": "EUR",
            "country": "NL",
            "language": "nl",
        ])
    }

    @Test
    func detectingTheCoreConfigOnlyReads() {
        #expect(SystemPagesServerRequest.detectCoreConfig.call == .read("config/core/detect"))
    }

    @Test
    func reloadingAllIsAnAction() {
        let request = SystemPagesServerRequest.reloadAll
        #expect(request.call.fields == ["domain": "homeassistant", "service": "reload_all"])
        #expect(request.changesServer)
        #expect(!request.isDestructive)
    }

    @Test
    func restartingIsDestructive() {
        let restart = SystemPagesServerRequest.restartHomeAssistant(safeMode: false)
        #expect(restart.call.transport == .webSocket(type: "call_service"))
        #expect(restart.call.fields == ["domain": "homeassistant", "service": "restart"])
        #expect(restart.changesServer)
        #expect(restart.isDestructive)
        let safeMode = SystemPagesServerRequest.restartHomeAssistant(safeMode: true)
        #expect(safeMode.call.fields == [
            "domain": "homeassistant",
            "service": "restart",
            "service_data": ["safe_mode": true],
        ])
        #expect(safeMode.isDestructive)
    }

    @Test
    func hostInfoIsReadThroughTheSupervisor() {
        let call = SystemPagesServerRequest.hostInfo.call
        #expect(call.fields == ["endpoint": "/host/info", "method": "get"])
        #expect(!call.changesServer)
    }

    @Test
    func rebootingAndShuttingDownTheHostAreNotTimedOut() {
        let reboot = SystemPagesServerRequest.rebootHost
        #expect(reboot.call.transport == .webSocket(type: "supervisor/api"))
        #expect(reboot.call.fields == .object(["endpoint": "/host/reboot", "method": "post", "timeout": .null]))
        #expect(reboot.changesServer)
        #expect(reboot.isDestructive)
        #expect(reboot.call.key == "supervisor/api POST /host/reboot")
        let shutdown = SystemPagesServerRequest.shutdownHost
        #expect(shutdown.call.fields == .object(["endpoint": "/host/shutdown", "method": "post", "timeout": .null]))
        #expect(shutdown.isDestructive)
    }

    @Test
    func subscriptionsStartAsTheFrontendStartsThem() {
        #expect(SystemPagesSubscription.integrationLog(integration: "zha").call
            == .read("system_log/subscribe_raw", ["integration": "zha"]))
        #expect(SystemPagesSubscription.systemHealth.call == .read("system_health/info"))
    }

    @Test
    func unitSystemsAreTheServers() {
        #expect(CoreUnitSystem.allCases.map(\.rawValue) == ["metric", "us_customary", "unknown"])
    }
}
