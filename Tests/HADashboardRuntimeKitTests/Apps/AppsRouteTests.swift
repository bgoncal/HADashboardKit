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
        // An app's own interface is a web page at the server's address for it, not a page of these.
        #expect(AppsRoute.interfaceAddress(slug: "core_configurator") == "/app/core_configurator")
    }

    @Test func thePagesDrawnAreTheListAndAnAppsTabs() {
        #expect(AppsRoute.installed.hasPage)
        #expect(AppsRoute.app(slug: "a", tab: .info, isFromStore: false).hasPage)
        #expect(AppsRoute.app(slug: "a", tab: .documentation, isFromStore: false).hasPage)
        #expect(AppsRoute.app(slug: "a", tab: .configuration, isFromStore: false).hasPage)
        // An app's log is the logs page's, for the app.
        #expect(!AppsRoute.app(slug: "a", tab: .logs, isFromStore: false).hasPage)
        #expect(AppsRoute.logsAddress(slug: "core_ssh") == "/config/logs?provider=core_ssh")
        #expect(!AppsRoute.available.hasPage)
        #expect(!AppsRoute.repositories.hasPage)
        #expect(!AppsRoute.registries.hasPage)
        #expect(!AppsRoute.info.hasPage)
    }
}
