import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// What the Apps pages send, set against the frontend's own messages (`src/data/hassio/addon.ts`,
/// `common.ts`, `src/data/supervisor/supervisor.ts`).
struct AppsServerRequestTests {
    private func message(_ request: AppsServerRequest) -> HADashboardValue? {
        request.message.webSocketMessage
    }

    @Test func theReadingsAreSentAsTheFrontendSendsThem() {
        #expect(message(.apps) == ["type": "supervisor/api", "endpoint": "/addons", "method": "get"])
        #expect(message(.jobs) == ["type": "supervisor/api", "endpoint": "/jobs/info", "method": "get"])
        #expect(message(.app(slug: "core_mosquitto"))
            == ["type": "supervisor/api", "endpoint": "/addons/core_mosquitto/info", "method": "get"])
        #expect(message(.stats(slug: "core_mosquitto"))
            == ["type": "supervisor/api", "endpoint": "/addons/core_mosquitto/stats", "method": "get"])
        // Asked before a start, with no data: the saved options are the ones validated.
        #expect(message(.validateOptions(slug: "core_mosquitto")) == [
            "type": "supervisor/api", "endpoint": "/addons/core_mosquitto/options/validate", "method": "post",
        ])
        for request in [AppsServerRequest.apps, .jobs, .app(slug: "a"), .stats(slug: "a"), .changelog(slug: "a"),
                        .validateOptions(slug: "a")] {
            #expect(!request.changesServer)
            #expect(!request.isDestructive)
        }
    }

    @Test func theChangelogIsReadOverTheRESTAPI() {
        let request = AppsServerRequest.changelog(slug: "core_mosquitto")
        #expect(request.message == .rest(path: "hassio/addons/core_mosquitto/changelog"))
        #expect(request.message.restAddress == "/api/hassio/addons/core_mosquitto/changelog")
        #expect(request.message.webSocketMessage == nil)
        #expect(AppsServerRequest.apps.message.restAddress == nil)
    }

    @Test func theActionsWaitForTheSupervisorWithoutALimit() {
        // `timeout: null`, said outright: a literal would leave a null out.
        func unlimited(_ endpoint: String, data: HADashboardValue? = nil) -> HADashboardValue {
            var message: [String: HADashboardValue] = [
                "type": "supervisor/api", "endpoint": .string(endpoint), "method": "post", "timeout": .null,
            ]
            message["data"] = data
            return .object(message)
        }
        #expect(message(.reloadStore) == unlimited("/store/reload"))
        #expect(message(.start(slug: "a_b")) == unlimited("/addons/a_b/start"))
        #expect(message(.stop(slug: "a_b")) == unlimited("/addons/a_b/stop"))
        #expect(message(.restart(slug: "a_b")) == unlimited("/addons/a_b/restart"))
        #expect(message(.rebuild(slug: "a_b")) == unlimited("/addons/a_b/rebuild"))
        #expect(message(.uninstall(slug: "a_b", removesConfiguration: true))
            == unlimited("/addons/a_b/uninstall", data: ["remove_config": true]))
        #expect(message(.uninstall(slug: "a_b", removesConfiguration: false))
            == unlimited("/addons/a_b/uninstall", data: ["remove_config": false]))
        #expect(message(.reloadStore)?.objectValue?["timeout"] == .null)
        // A reading or a setting has no `timeout` at all: the server's own limit holds.
        #expect(message(.apps)?.objectValue?.keys.contains("timeout") == false)
        #expect(message(.setProtected(slug: "a", true))?.objectValue?.keys.contains("timeout") == false)
        for request in [AppsServerRequest.reloadStore, .start(slug: "a"), .stop(slug: "a"), .restart(slug: "a"),
                        .rebuild(slug: "a"), .uninstall(slug: "a", removesConfiguration: false)] {
            #expect(request.changesServer)
        }
    }

    @Test func aSettingIsSentAlone() {
        func options(_ change: AppOptionChange) -> HADashboardValue? {
            message(.setOption(slug: "a_b", change))
        }
        #expect(options(.boot(.manual)) == [
            "type": "supervisor/api", "endpoint": "/addons/a_b/options", "method": "post", "data": ["boot": "manual"],
        ])
        #expect(options(.boot(.auto))?["data"] == ["boot": "auto"])
        #expect(options(.watchdog(true))?["data"] == ["watchdog": true])
        #expect(options(.autoUpdate(false))?["data"] == ["auto_update": false])
        #expect(options(.ingressPanel(true))?["data"] == ["ingress_panel": true])
        #expect(message(.setProtected(slug: "a_b", false)) == [
            "type": "supervisor/api", "endpoint": "/addons/a_b/security", "method": "post",
            "data": ["protected": false],
        ])
        #expect(AppsServerRequest.setOption(slug: "a", .watchdog(true)).changesServer)
        #expect(AppsServerRequest.setProtected(slug: "a", true).changesServer)
    }

    @Test func theStoreIsReadAndAnAppInstalledWithoutALimit() {
        #expect(message(.store) == .object([
            "type": "supervisor/api", "endpoint": "/store", "method": "get", "timeout": .null,
        ]))
        #expect(message(.install(slug: "core_samba")) == .object([
            "type": "supervisor/api", "endpoint": "/addons/core_samba/install", "method": "post", "timeout": .null,
        ]))
        #expect(!AppsServerRequest.store.changesServer)
        #expect(AppsServerRequest.install(slug: "a").changesServer)
        #expect(!AppsServerRequest.install(slug: "a").isDestructive)
        #expect(!AppsServerRequest.store.isDestructive)
    }

    @Test func theDocumentationIsReadOverTheRESTAPI() {
        let request = AppsServerRequest.documentation(slug: "core_mosquitto")
        #expect(request.message == .rest(path: "hassio/addons/core_mosquitto/documentation"))
        #expect(request.message.restAddress == "/api/hassio/addons/core_mosquitto/documentation")
        #expect(!request.changesServer)
        #expect(!request.isDestructive)
    }

    @Test func theConfigurationIsSavedAsTheFrontendSavesIt() {
        func options(_ data: [String: HADashboardValue]) -> HADashboardValue {
            .object([
                "type": "supervisor/api", "endpoint": "/addons/a_b/options", "method": "post", "data": .object(data),
            ])
        }
        // Options are validated first, with the options themselves, then saved under `options`.
        #expect(message(.validateOptions(slug: "a_b", options: ["port": 1883])) == [
            "type": "supervisor/api", "endpoint": "/addons/a_b/options/validate", "method": "post",
            "data": ["port": 1883],
        ])
        #expect(message(.setOptions(slug: "a_b", options: ["port": 1883])) == options(["options": ["port": 1883]]))
        // Put back to their defaults with a `null`, said outright.
        #expect(message(.setOptions(slug: "a_b", options: nil)) == options(["options": .null]))
        #expect(message(.setNetwork(slug: "a_b", ports: ["1883/tcp": 1883, "8884/tcp": nil]))
            == options(["network": .object(["1883/tcp": 1883, "8884/tcp": .null])]))
        #expect(message(.setNetwork(slug: "a_b", ports: nil)) == options(["network": .null]))
        #expect(message(.setAudio(slug: "a_b", input: "mic", output: nil))
            == options(["audio_input": "mic", "audio_output": .null]))
        #expect(message(.setAudio(slug: "a_b", input: nil, output: "hdmi"))
            == options(["audio_input": .null, "audio_output": "hdmi"]))
        #expect(message(.audioHardware) == ["type": "supervisor/api", "endpoint": "/hardware/audio", "method": "get"])
        for request in [AppsServerRequest.setOptions(slug: "a", options: [:]), .setOptions(slug: "a", options: nil),
                        .setNetwork(slug: "a", ports: [:]), .setNetwork(slug: "a", ports: nil),
                        .setAudio(slug: "a", input: nil, output: nil)] {
            #expect(request.changesServer)
        }
        #expect(!AppsServerRequest.audioHardware.changesServer)
        #expect(!AppsServerRequest.validateOptions(slug: "a", options: [:]).changesServer)
        // Throwing the options away is asked about first; nothing else of the configuration is.
        #expect(AppsServerRequest.setOptions(slug: "a", options: nil).isDestructive)
        #expect(!AppsServerRequest.setOptions(slug: "a", options: [:]).isDestructive)
        #expect(!AppsServerRequest.setNetwork(slug: "a", ports: nil).isDestructive)
        #expect(!AppsServerRequest.setAudio(slug: "a", input: nil, output: nil).isDestructive)
    }

    @Test func theRepositoriesAreManagedWithoutALimit() {
        #expect(message(.repositories) == .object([
            "type": "supervisor/api", "endpoint": "/store/repositories", "method": "get", "timeout": .null,
        ]))
        #expect(message(.addRepository(url: "https://example.com/r")) == .object([
            "type": "supervisor/api", "endpoint": "/store/repositories", "method": "post",
            "data": ["repository": "https://example.com/r"], "timeout": .null,
        ]))
        #expect(message(.removeRepository(slug: "0a1b2c3d")) == .object([
            "type": "supervisor/api", "endpoint": "/store/repositories/0a1b2c3d", "method": "delete", "timeout": .null,
        ]))
        #expect(!AppsServerRequest.repositories.changesServer)
        #expect(AppsServerRequest.addRepository(url: "a").changesServer)
        #expect(!AppsServerRequest.addRepository(url: "a").isDestructive)
        #expect(AppsServerRequest.removeRepository(slug: "a").changesServer)
        #expect(AppsServerRequest.removeRepository(slug: "a").isDestructive)
    }

    @Test func theRegistriesAreManagedAsTheFrontendManagesThem() {
        let login = ContainerRegistryLogin(host: "ghcr.io", username: "someone", password: "s3cret")
        #expect(message(.registries)
            == ["type": "supervisor/api", "endpoint": "/docker/registries", "method": "get"])
        #expect(message(.addRegistry(login)) == [
            "type": "supervisor/api", "endpoint": "/docker/registries", "method": "post",
            "data": ["ghcr.io": ["username": "someone", "password": "s3cret"]],
        ])
        #expect(message(.removeRegistry(host: "ghcr.io"))
            == ["type": "supervisor/api", "endpoint": "/docker/registries/ghcr.io", "method": "delete"])
        #expect(!AppsServerRequest.registries.changesServer)
        #expect(AppsServerRequest.addRegistry(login).changesServer)
        #expect(!AppsServerRequest.addRegistry(login).isDestructive)
        #expect(AppsServerRequest.removeRegistry(host: "a").changesServer)
        #expect(AppsServerRequest.removeRegistry(host: "a").isDestructive)
    }

    @Test func aRegistrysPasswordIsNeverPrinted() {
        let login = ContainerRegistryLogin(host: "ghcr.io", username: "someone", password: "s3cret")
        let request = AppsServerRequest.addRegistry(login)
        var dumped = ""
        dump(request, to: &dumped)
        for text in ["\(login)", String(reflecting: login), "\(request)", String(reflecting: request), dumped] {
            #expect(!text.contains("s3cret"))
            #expect(text.contains("ghcr.io"))
        }
    }

    @Test func whatDeletesStopsOrLowersProtectionIsDestructive() {
        #expect(AppsServerRequest.uninstall(slug: "a", removesConfiguration: false).isDestructive)
        #expect(AppsServerRequest.stop(slug: "a").isDestructive)
        #expect(AppsServerRequest.restart(slug: "a").isDestructive)
        #expect(AppsServerRequest.rebuild(slug: "a").isDestructive)
        #expect(AppsServerRequest.setProtected(slug: "a", false).isDestructive)
        #expect(!AppsServerRequest.setProtected(slug: "a", true).isDestructive)
        #expect(!AppsServerRequest.start(slug: "a").isDestructive)
        #expect(!AppsServerRequest.reloadStore.isDestructive)
        #expect(!AppsServerRequest.setOption(slug: "a", .boot(.manual)).isDestructive)
    }

    @Test func theEventsAreSubscribedToAsTheFrontendDoes() {
        #expect(AppsServerSubscription.supervisorEvents.webSocketMessage == ["type": "supervisor/subscribe"])
        #expect(AppsServerSubscription.allCases.map(\.rawValue) == ["supervisor/subscribe"])
        #expect(AppsServerMessage.supervisorCommand == "supervisor/api")
    }

    @Test func theVocabulariesAreTheFrontends() {
        #expect(AppsSupervisorMethod.allCases.map(\.rawValue) == ["get", "post", "delete"])
        #expect(AppsRequestTimeout.allCases.map(\.rawValue) == ["serverDefault", "unlimited"])
        #expect(AppStage.allCases.map(\.rawValue) == ["stable", "experimental", "deprecated", "unknown"])
        #expect(AppState.allCases.map(\.rawValue) == ["startup", "started", "stopped", "error", "unknown"])
        #expect(AppBoot.allCases.map(\.rawValue) == ["auto", "manual", "unknown"])
        #expect(AppStartup.allCases.map(\.rawValue)
            == ["initialize", "system", "services", "application", "once", "unknown"])
        #expect(AppRole.allCases.map(\.rawValue)
            == ["default", "homeassistant", "backup", "manager", "admin", "unknown"])
        #expect(AppArmor.allCases.map(\.rawValue) == ["disable", "default", "profile", "unknown"])
        #expect(AppOperation.allCases.map(\.rawValue) == ["install", "uninstall", "unknown"])
        #expect(AppTab.allCases.map(\.rawValue) == ["info", "documentation", "config", "logs", "unknown"])
        #expect(AppCapability.allCases.map(\.rawValue) == [
            "stage", "rating", "host_network", "full_access", "homeassistant_api", "hassio_api", "docker_api",
            "host_pid", "apparmor", "auth_api", "ingress", "signed", "unknown",
        ])
        #expect(AppCapability.maximumRating == 8)
        // What this version does not know reads as unknown.
        #expect(AppStage("beta") == .unknown)
        #expect(AppStage(nil) == .unknown)
        #expect(AppState("stopping") == .unknown)
        #expect(AppBoot("manual_only") == .unknown)
        #expect(AppStartup("later") == .unknown)
        #expect(AppRole("root") == .unknown)
        #expect(AppArmor("strict") == .unknown)
        #expect(AppOperation("update") == .unknown)
    }
}
