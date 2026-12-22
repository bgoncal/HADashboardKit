import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// An app's info as the pages read it, and the Supervisor's events laid over it
/// (`HassioAddonInfo`, `HassioAddonDetails`, `parseSupervisorAppEvent`, `fetchAppOperations`).
struct SupervisorAppTests {
    private static let ssh: HADashboardValue = [
        "slug": "a0d7b954_ssh", "name": "Advanced SSH & Web Terminal", "description": "A terminal",
        "stage": "experimental", "state": "started", "version": "21.0.3", "version_latest": "21.0.4",
        "update_available": true, "icon": true, "logo": false, "available": true, "build": false,
        "url": "https://github.com/hassio-addons/addon-ssh", "system_managed": false, "changelog": true,
        "documentation": true, "long_description": "# SSH", "rating": 2, "boot": "auto", "startup": "services",
        "watchdog": true, "auto_update": false, "ingress": true, "ingress_panel": true, "protected": false,
        "hostname": "a0d7b954-ssh", "webui": .null, "host_network": true, "full_access": true,
        "homeassistant_api": true, "hassio_api": true, "hassio_role": "manager", "docker_api": true,
        "host_pid": true, "apparmor": "disable", "auth_api": true, "signed": true,
    ]

    @Test func anAppsFieldsAreRead() {
        let app = SupervisorApp(value: Self.ssh)
        #expect(app.id == "a0d7b954_ssh")
        #expect(app.name == "Advanced SSH & Web Terminal")
        #expect(app.summary == "A terminal")
        #expect(app.stage == .experimental)
        #expect(app.state == .started)
        #expect(app.version == "21.0.3")
        #expect(app.latestVersion == "21.0.4")
        #expect(app.isInstalled)
        #expect(app.isUpdateAvailable)
        #expect(app.hasIcon)
        #expect(!app.hasLogo)
        #expect(app.isAvailable)
        #expect(!app.isBuiltLocally)
        #expect(!app.isSystemManaged)
        #expect(app.url == "https://github.com/hassio-addons/addon-ssh")
        #expect(app.hasChangelog)
        #expect(app.hasDocumentation)
        #expect(app.longDescription == "# SSH")
        #expect(app.rating == 2)
        #expect(app.boot == .auto)
        #expect(app.startup == .services)
        #expect(app.hasWatchdog)
        #expect(!app.isAutoUpdated)
        #expect(app.hasIngress)
        #expect(app.showsInSidebar)
        #expect(app.isProtected == false)
        #expect(app.hostname == "a0d7b954-ssh")
        #expect(app.webUI == nil)
        #expect(app.role == .manager)
        #expect(app.roleName == "manager")
        #expect(app.appArmor == .disable)
        #expect(app.isRunning)
        #expect(app.showsIngressUI)
        #expect(!app.showsWebUI)
        #expect(app.usesProtectedOptions)
        #expect(app.iconPath == "/api/hassio/addons/a0d7b954_ssh/icon")
        #expect(app.logoPath == "/api/hassio/addons/a0d7b954_ssh/logo")
        #expect(app.capabilities == [
            .stage, .rating, .hostNetwork, .fullAccess, .homeAssistantAPI, .supervisorAPI, .dockerAPI, .hostPID,
            .appArmor, .authAPI, .ingress, .signed,
        ])
    }

    @Test func anAppThatSaysLittleReadsAsTheFrontendTakesIt() {
        let app = SupervisorApp(value: [
            "slug": "local_x", "name": "X [Deprecated] ", "stage": "deprecated", "version": .null,
            "apparmor": "default",
            "hassio_api": true, "hassio_role": "default", "webui": "http://[HOST]:8099/", "state": "started",
        ])
        #expect(app.displayName == "X")
        #expect(!app.isInstalled)
        #expect(app.version == nil)
        #expect(app.isAvailable)
        #expect(app.isProtected == nil)
        #expect(app.longDescription == nil)
        #expect(!app.usesProtectedOptions)
        // The Supervisor's role only shows for a manager or an admin; the default AppArmor profile not at all.
        #expect(app.capabilities == [.stage, .rating])
        #expect(app.showsWebUI)
        #expect(app.webUIAddress(host: "homeassistant.local") == "http://homeassistant.local:8099/")
        // A stable app keeps its name whatever it ends with.
        #expect(SupervisorApp(value: ["name": "Y [deprecated]", "stage": "stable"]).displayName == "Y [deprecated]")
        // Only an http or https address is one to open.
        #expect(SupervisorApp(value: ["webui": "javascript:alert(1)"]).webUIAddress(host: "h") == nil)
        #expect(SupervisorApp(value: [:]).webUIAddress(host: "h") == nil)
        // A stopped app offers neither interface.
        let stopped = app.applying(["state": "stopped"])
        #expect(!stopped.showsWebUI)
        #expect(!stopped.showsIngressUI)
    }

    @Test func theListIsReadFromTheSupervisorsAnswer() {
        let list = SupervisorApp.list(from: ["addons": [Self.ssh, ["name": "No slug"], ["slug": "b", "name": "B"]]])
        #expect(list.map(\.slug) == ["a0d7b954_ssh", "b"])
        #expect(SupervisorApp.list(from: .null).isEmpty)
    }

    @Test func theChangelogIsCutToWhatIsNewer() {
        let app = SupervisorApp(value: ["version": "1.1.0", "version_latest": "1.2.0"])
        let text = "# Changelog\n\n## 1.2.0\n\n- New\n\n## 1.1.0\n\n- Old\n"
        #expect(app.changelog(from: text) == "\n## 1.2.0\n\n- New\n\n#")
        // Not when the latest version is not above the installed one, or one of them is not named.
        let reversed = "## 1.1.0\n\n- Old\n\n## 1.2.0\n\n- New\n"
        #expect(app.changelog(from: reversed) == reversed)
        #expect(app.changelog(from: "## 1.2.0\n- New") == "## 1.2.0\n- New")
        #expect(SupervisorApp(value: [:]).changelog(from: "# Changelog\nAll") == "All")
    }

    @Test func theUpdateEntityIsTheOneOfTheAppsDevice() {
        let app = SupervisorApp(value: ["slug": "core_mosquitto"])
        let devices: HADashboardValue = [
            ["id": "d1", "identifiers": [["hassio", "core_ssh"]]],
            ["id": "d2", "identifiers": [["mqtt", "core_mosquitto"], ["hassio", "core_mosquitto"]]],
        ]
        let entities = [
            "update.mosquitto_broker_update": "d2", "sensor.mosquitto_broker_cpu_percent": "d2",
            "update.ssh_update": "d1",
        ]
        #expect(app.updateEntityId(devices: devices, entityDevices: entities) == "update.mosquitto_broker_update")
        #expect(app.updateEntityId(devices: devices, entityDevices: ["sensor.x": "d2"]) == nil)
        #expect(app.updateEntityId(devices: [], entityDevices: entities) == nil)
        let other = SupervisorApp(value: ["slug": "other"])
        #expect(other.updateEntityId(devices: devices, entityDevices: entities) == nil)
    }

    // MARK: Events

    @Test func anAppsEventCarriesItsStateAndSettings() {
        // The Supervisor's older event: the state only.
        #expect(AppEvent(value: ["event": "addon", "slug": "core_ssh", "state": "started"])
            == .app(slug: "core_ssh", update: ["state": "started"]))
        // "stopping" is never an app's state: it runs until it stops.
        #expect(AppEvent(value: ["event": "addon", "slug": "core_ssh", "state": "stopping"])
            == .app(slug: "core_ssh", update: [:]))
        // The newer one: the whole status of an installed app.
        let status: HADashboardValue = [
            "event": "app", "slug": "core_ssh", "state": "stopped", "version": "1.0.0", "version_latest": "1.1.0",
            "update_available": true, "boot": "manual", "watchdog": false, "ingress_panel": true, "protected": true,
            "auto_update": false, "something_else": 1,
        ]
        #expect(AppEvent(value: status) == .app(slug: "core_ssh", update: [
            "state": "stopped", "version": "1.0.0", "version_latest": "1.1.0", "update_available": true,
            "boot": "manual", "watchdog": false, "ingress_panel": true, "protected": true, "auto_update": false,
        ]))
        // No version, no settings: the app is not installed.
        let notInstalled = AppEvent(value: [
            "event": "app", "slug": "core_ssh", "state": "unknown", "version": .null, "boot": "auto",
        ])
        #expect(notInstalled == .app(slug: "core_ssh", update: ["state": "unknown", "version": .null]))
        #expect(AppEvent(value: ["event": "app"]) == nil)
    }

    @Test func aStoreReloadAndAManagersJobAreEvents() {
        #expect(AppEvent(value: ["event": "store_reloaded"]) == .store)
        #expect(AppEvent(value: [
            "event": "job", "data": ["name": "addon_manager_install", "reference": "core_ssh", "done": false],
        ]) == .job(slug: "core_ssh", operation: "install", isDone: false))
        #expect(AppEvent(value: [
            "event": "job", "data": ["name": "app_manager_uninstall", "reference": "core_ssh", "done": true],
        ]) == .job(slug: "core_ssh", operation: "uninstall", isDone: true))
        // A job with no reference yet, another job, another event: nothing of an app.
        #expect(AppEvent(value: ["event": "job", "data": ["name": "addon_manager_install", "reference": .null]]) == nil)
        #expect(AppEvent(value: ["event": "job", "data": ["name": "backup_manager_full", "reference": "x"]]) == nil)
        #expect(AppEvent(value: ["event": "job", "data": ["name": "addon_manager_", "reference": "x"]]) == nil)
        #expect(AppEvent(value: ["event": "supervisor_update", "update_key": "addon", "data": [:]]) == nil)
        #expect(AppEvent(value: .null) == nil)
    }

    @Test func theJobsThatRunAreFoundAmongTheirChildren() {
        let jobs: HADashboardValue = ["jobs": [
            ["name": "addon_manager_install", "reference": "a", "done": false, "child_jobs": []],
            ["name": "addon_manager_update", "reference": "b", "done": true, "child_jobs": []],
            ["name": "backup_manager_partial_restore", "reference": "slug", "done": false, "child_jobs": [
                ["name": "app_manager_restore", "reference": "c", "done": false, "child_jobs": []],
            ]],
        ]]
        #expect(AppEvent.operations(inJobs: jobs) == ["a": "install", "c": "restore"])
        #expect(AppEvent.operations(inJobs: .null).isEmpty)
    }

    // MARK: The installed list

    @Test func theListFollowsTheEvents() {
        var installed = InstalledApps(
            apps: ["addons": [["slug": "a", "name": "beta", "state": "stopped"], ["slug": "b", "name": "Alpha"]]],
            jobs: ["jobs": [["name": "addon_manager_uninstall", "reference": "b", "done": false]]]
        )
        #expect(installed.operations == ["b": .uninstall])
        #expect(installed.apply(.app(slug: "a", update: ["state": "started"])) == .none)
        #expect(installed.apps.first?.state == .started)
        #expect(installed.apply(.store) == .reload)
        // An install of an app the list does not have yet: its info is read to list it meanwhile.
        #expect(installed.apply(.job(slug: "c", operation: "install", isDone: false)) == .readInstalling(slug: "c"))
        #expect(installed.apply(.job(slug: "c", operation: "install", isDone: false)) == .none)
        #expect(installed.operations["c"] == .install)
        installed.addInstalling(SupervisorApp(value: ["slug": "c", "name": "Gamma"]))
        installed.addInstalling(SupervisorApp(value: ["slug": "c", "name": "Gamma"]))
        installed.addInstalling(SupervisorApp(value: ["slug": "d", "name": "Not installing"]))
        #expect(installed.apps.map(\.slug) == ["a", "b", "c"])
        // An update or a rebuild is not shown; an install of a listed app asks for nothing.
        #expect(installed.apply(.job(slug: "a", operation: "update", isDone: false)) == .none)
        #expect(installed.operations["a"] == nil)
        #expect(installed.apply(.job(slug: "a", operation: "install", isDone: false)) == .none)
        // A job that ends: the list is read again.
        #expect(installed.apply(.job(slug: "b", operation: "uninstall", isDone: true)) == .reload)
        #expect(installed.operations["b"] == nil)
    }

    @Test func theListIsSearchedAndSortedByName() {
        let installed = InstalledApps(apps: [
            SupervisorApp(value: ["slug": "core_mosquitto", "name": "mosquitto broker", "description": "MQTT"]),
            SupervisorApp(value: [
                "slug": "core_ssh", "name": "Terminal", "description": "Shell", "update_available": true,
            ]),
            SupervisorApp(value: ["slug": "core_configurator", "name": "File editor", "description": "Edits"]),
        ])
        let locale = Locale(identifier: "en")
        #expect(installed.shown(filter: "", locale: locale).map(\.slug)
            == ["core_configurator", "core_mosquitto", "core_ssh"])
        #expect(installed.shown(filter: "MQTT", locale: locale).map(\.slug) == ["core_mosquitto"])
        #expect(installed.shown(filter: "term", locale: locale).map(\.slug) == ["core_ssh"])
        #expect(installed.shown(filter: "CONFIGURATOR", locale: locale).map(\.slug) == ["core_configurator"])
        #expect(installed.shown(filter: "nothing", locale: locale).isEmpty)
        #expect(installed.updateCount == 1)
        #expect(InstalledApps(apps: ["addons": []], jobs: nil) == InstalledApps())
    }

    @Test func theStatsAndTheValidationAreRead() {
        let stats = AppStats(value: [
            "cpu_percent": 0.4, "memory_percent": 3.2, "memory_usage": 100, "memory_limit": 200,
        ])
        #expect(stats == AppStats(cpuPercent: 0.4, memoryPercent: 3.2, memoryUsage: 100, memoryLimit: 200))
        #expect(AppStats(value: ["cpu_percent": .null]) == AppStats())
        let invalid = AppOptionsValidation(value: [
            "message": "Missing option 'logins' in root. Got {'logins': None}", "valid": false, "pwned": .null,
        ])
        #expect(!invalid.isValid)
        #expect(invalid.summary == "Missing option 'logins' in root.")
        #expect(AppOptionsValidation(value: ["message": "", "valid": true]).isValid)
        #expect(!AppOptionsValidation(value: .null).isValid)
    }
}
