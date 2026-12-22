import HADashboardRuntimeKit
import Testing

/// The developer tools' and discovery browsers' addresses, as `tools-router.ts` and
/// `ha-panel-config.ts` write them, with the spellings from before the tools moved
/// (`src/layouts/home-assistant.ts`).
@Suite
struct ToolsRouteTests {
    @Test(arguments: [
        ("/config/tools/state", SystemPagesRoute.toolsState(SystemPagesQuery())),
        ("/developer-tools/state", .toolsState(SystemPagesQuery())),
        ("/config/developer-tools/state", .toolsState(SystemPagesQuery())),
        (
            "/config/tools/state?search=ceiling&open=light.ceiling&view=set_state",
            .toolsState(SystemPagesQuery("search=ceiling&open=light.ceiling&view=set_state"))
        ),
        ("/config/tools/action", .toolsAction(SystemPagesQuery())),
        ("/config/tools/action?service=light.turn_on", .toolsAction(SystemPagesQuery("service=light.turn_on"))),
        ("/developer-tools/action", .toolsAction(SystemPagesQuery())),
        ("/config/tools/template", .toolsTemplate),
        ("/developer-tools/template", .toolsTemplate),
        ("/config/tools/event", .toolsEvent),
        ("/developer-tools/event", .toolsEvent),
        ("/config/tools/statistics", .toolsStatistics(SystemPagesQuery())),
        ("/developer-tools/statistics", .toolsStatistics(SystemPagesQuery())),
        ("/config/tools/action-history", .toolsActionHistory),
        ("/config/tools/debug-console", .toolsDebugConsole),
        ("/config/dhcp", .dhcp(SystemPagesQuery())),
        (
            "/config/dhcp?mac_address=AA%3ABB%3ACC%3ADD%3AEE%3AFF",
            .dhcp(SystemPagesQuery("mac_address=AA:BB:CC:DD:EE:FF"))
        ),
        ("/config/ssdp", .ssdp(SystemPagesQuery())),
        ("/config/zeroconf", .zeroconf(SystemPagesQuery())),
        ("/config/zeroconf/", .zeroconf(SystemPagesQuery())),
    ])
    func addresses(_ address: String, _ route: SystemPagesRoute) {
        #expect(SystemPagesRoute(address: address) == route)
    }

    @Test
    func whatIsNoToolOfThese() {
        #expect(SystemPagesRoute(address: "/config/tools") == nil)
        #expect(SystemPagesRoute(address: "/config/tools/debug") == nil)
        #expect(SystemPagesRoute(address: "/config/tools/state/extra") == nil)
        #expect(SystemPagesRoute(address: "/developer-tools") == nil)
    }

    @Test
    func addressesAreWrittenUnderTheToolsNewHome() {
        #expect(SystemPagesRoute(address: "/developer-tools/state?open=light.ceiling")?.address
            == "/config/tools/state?open=light.ceiling")
        #expect(SystemPagesRoute.toolsActionHistory.address == "/config/tools/action-history")
        #expect(SystemPagesRoute.toolsDebugConsole.address == "/config/tools/debug-console")
        #expect(SystemPagesRoute.dhcp(SystemPagesQuery("mac_address=AA:BB")).address
            == "/config/dhcp?mac_address=AA%3ABB")
        #expect(SystemPagesRoute.ssdp(SystemPagesQuery()).address == "/config/ssdp")
        #expect(SystemPagesRoute.zeroconf(SystemPagesQuery()).address == "/config/zeroconf")
    }
}
