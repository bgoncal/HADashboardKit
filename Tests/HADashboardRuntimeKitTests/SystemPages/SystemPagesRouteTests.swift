import HADashboardRuntimeKit
import Testing

/// The frontend's addresses, as its routers write them (`ha-config-backup.ts`,
/// `tools-router.ts`, `ha-config-hardware.ts`, `ha-panel-config.ts`) and its links carry them.
@Suite
struct SystemPagesRouteTests {
    @Test(arguments: [
        ("/config/backup", SystemPagesRoute.backupOverview),
        ("/config/backup/", .backupOverview),
        ("/config/backup/overview", .backupOverview),
        ("/config/backup/backups", .backups(SystemPagesQuery())),
        ("/config/backup/backups?type=manual", .backups(SystemPagesQuery("type=manual"))),
        ("/config/backup/details/abc123", .backupDetails(id: "abc123")),
        ("/config/backup/settings", .backupSettings),
        ("/config/backup/app-update-backups", .backupAppUpdates),
        ("/config/backup/location/hassio.local", .backupLocation(agentId: "hassio.local")),
        ("/config/backup/location/cloud.cloud", .backupLocation(agentId: "cloud.cloud")),
    ])
    func backups(_ address: String, _ route: SystemPagesRoute) {
        #expect(SystemPagesRoute(address: address) == route)
    }

    @Test
    func whatIsNoPageOfThese() {
        #expect(SystemPagesRoute(address: "/config/backup/details") == nil)
        #expect(SystemPagesRoute(address: "/config/backup/details/a/b") == nil)
        #expect(SystemPagesRoute(address: "/config/repairs") == nil)
        #expect(SystemPagesRoute(address: "/config/integrations") == nil)
        #expect(SystemPagesRoute(address: "/lovelace") == nil)
        #expect(SystemPagesRoute(address: "") == nil)
    }

    @Test
    func anAddressIsWrittenBackAsTheFrontendWritesIt() {
        #expect(SystemPagesRoute.backupOverview.address == "/config/backup/overview")
        #expect(SystemPagesRoute.backupDetails(id: "abc 1").address == "/config/backup/details/abc%201")
        #expect(SystemPagesRoute(address: "/config/backup/details/abc%201") == .backupDetails(id: "abc 1"))
        #expect(SystemPagesRoute.backupLocation(agentId: "hassio.local").address
            == "/config/backup/location/hassio.local")
    }

    @Test(arguments: [
        ("/config/general", SystemPagesRoute.general),
        ("/config/logs", .logs(SystemPagesQuery())),
        ("/config/logs?search=zha", .logs(SystemPagesQuery("search=zha"))),
        ("/config/logs?provider=supervisor", .logs(SystemPagesQuery("provider=supervisor"))),
        ("/config/repairs?dialog=system-health", .systemInformation),
        ("/config/entity-id-format", .entityIdFormat),
        ("/config/ai", .ai),
        ("/config/labs", .labs(SystemPagesQuery())),
        (
            "/config/labs?domain=frontend&preview_feature=winter_mode",
            .labs(SystemPagesQuery("domain=frontend&preview_feature=winter_mode"))
        ),
        ("/config/network", .network),
        ("/config/storage", .storage),
    ])
    func coreAndMachine(_ address: String, _ route: SystemPagesRoute) {
        #expect(SystemPagesRoute(address: address) == route)
        #expect(SystemPagesRoute(address: route.address) == route)
    }
}
