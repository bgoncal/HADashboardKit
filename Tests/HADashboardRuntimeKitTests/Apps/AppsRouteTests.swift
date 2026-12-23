import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// The Apps pages' addresses, as the frontend writes them (`ha-config-apps.ts`,
/// `ha-config-app-dashboard.ts`, `ha-config-apps-installed.ts`).
struct AppsRouteTests {
    @Test(arguments: [
        ("/config/apps", AppsRoute.installed),
        ("/config/apps/", .installed),
        ("/config/apps/installed", .installed),
        ("/config/apps/made-up", .installed),
        ("/config/apps/available", .available),
        ("/config/apps/available?search=mqtt", .available),
        ("/config/apps/available?repository_url=https%3A%2F%2Fexample.com%2Fmy+apps%23main%26x",
         .addRepository(url: "https://example.com/my apps#main&x")),
        ("/config/apps/available?repository_url=", .available),
        ("/config/app/x_tool?repository_url=https%3A%2F%2Fexample.com%2Fr",
         .appOfRepository(slug: "x_tool", repositoryURL: "https://example.com/r")),
        ("/config/app/x_tool/info?store=true&repository_url=https://example.com/é",
         .appOfRepository(slug: "x_tool", repositoryURL: "https://example.com/é")),
        ("/config/apps/repositories", .repositories),
        ("/config/apps/registries", .registries),
        ("/config/apps/info", .info),
        ("/config/app/core_mosquitto", .app(slug: "core_mosquitto", tab: .info, isFromStore: false)),
        ("/config/app/core_mosquitto/info", .app(slug: "core_mosquitto", tab: .info, isFromStore: false)),
        ("/config/app/core_mosquitto/info?store=true", .app(slug: "core_mosquitto", tab: .info, isFromStore: true)),
        ("/config/app/a0d7b954_ssh/documentation", .app(slug: "a0d7b954_ssh", tab: .documentation, isFromStore: false)),
        ("/config/app/a0d7b954_ssh/config", .app(slug: "a0d7b954_ssh", tab: .configuration, isFromStore: false)),
        ("/config/app/a0d7b954_ssh/logs", .app(slug: "a0d7b954_ssh", tab: .logs, isFromStore: false)),
        ("/config/app/a0d7b954_ssh/made-up", .app(slug: "a0d7b954_ssh", tab: .info, isFromStore: false)),
    ])
    func anAddressIsRead(_ address: String, _ route: AppsRoute) {
        #expect(AppsRoute(address: address) == route)
        #expect(AppsRoute(address: route.address) == route)
    }

    @Test(arguments: ["/config/app", "/config/app/", "/config/application_credentials", "/config/appsx",
                      "/config/system", "/app/core_mosquitto", "/hassio/ingress/core_mosquitto"])
    func anAddressOfAnotherPartIsNotRead(_ address: String) {
        #expect(AppsRoute(address: address) == nil)
    }

    @Test func theAddressesAreTheFrontends() {
        #expect(AppsRoute.installed.address == "/config/apps/installed")
        #expect(AppsRoute.available.address == "/config/apps/available")
        #expect(AppsRoute.repositories.address == "/config/apps/repositories")
        #expect(AppsRoute.registries.address == "/config/apps/registries")
        #expect(AppsRoute.info.address == "/config/apps/info")
        #expect(AppsRoute.app(slug: "core_mosquitto", tab: .info, isFromStore: false).address
            == "/config/app/core_mosquitto/info")
        #expect(AppsRoute.app(slug: "core_mosquitto", tab: .configuration, isFromStore: true).address
            == "/config/app/core_mosquitto/config?store=true")
        #expect(AppsRoute.addRepository(url: "https://example.com/é a").address
            == "/config/apps/available?repository_url=https%3A%2F%2Fexample.com%2F%C3%A9%20a")
        #expect(AppsRoute.appOfRepository(slug: "x", repositoryURL: "https://a.b/r").address
            == "/config/app/x/info?repository_url=https%3A%2F%2Fa.b%2Fr")
        // An app's own interface is a web page at the server's address for it, not a page of these.
        #expect(AppsRoute.interfaceAddress(slug: "core_configurator") == "/app/core_configurator")
    }

    @Test func everyPageIsDrawnButAnAppsLog() {
        #expect(AppsRoute.installed.hasPage)
        #expect(AppsRoute.app(slug: "a", tab: .info, isFromStore: false).hasPage)
        #expect(AppsRoute.app(slug: "a", tab: .documentation, isFromStore: false).hasPage)
        #expect(AppsRoute.app(slug: "a", tab: .configuration, isFromStore: false).hasPage)
        // An app's log is the logs page's, for the app.
        #expect(!AppsRoute.app(slug: "a", tab: .logs, isFromStore: false).hasPage)
        #expect(AppsRoute.logsAddress(slug: "core_ssh") == "/config/logs?provider=core_ssh")
        #expect(AppsRoute.available.hasPage)
        #expect(AppsRoute.repositories.hasPage)
        #expect(AppsRoute.registries.hasPage)
        #expect(AppsRoute.info.hasPage)
        #expect(AppsRoute.addRepository(url: "https://a.b").hasPage)
        #expect(AppsRoute.appOfRepository(slug: "a", repositoryURL: "https://a.b").hasPage)
    }

    @Test func withoutTheSupervisorTheListsAddressesLeadToTheInformation() {
        let app = AppsRoute.app(slug: "a", tab: .info, isFromStore: false)
        for route in [AppsRoute.installed, .available, .addRepository(url: "https://a.b"), .repositories, .registries,
                      .info] {
            #expect(route.resolved(hasSupervisor: true) == route)
            #expect(route.resolved(hasSupervisor: false) == .info)
        }
        #expect(app.resolved(hasSupervisor: false) == app)
    }
}
