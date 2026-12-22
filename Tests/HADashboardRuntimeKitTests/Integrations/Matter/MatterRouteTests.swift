import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// The addresses of `matter-config-panel`.
struct MatterRouteTests {
    @Test func everyAddressOfThePanelIsRead() {
        #expect(MatterRoute(address: "/config/matter") == .dashboard)
        #expect(MatterRoute(address: "/config/matter/dashboard") == .dashboard)
        #expect(MatterRoute(address: "/config/matter/add") == .add)
        #expect(MatterRoute(address: "/config/matter/options") == .options)
        #expect(MatterRoute(address: "/config/matter/visualization") == .visualization)
        #expect(MatterRoute(address: "/config/matter/dashboard?config_entry=01MATTER") == .dashboard)
    }

    @Test func otherAddressesAreNot() {
        #expect(MatterRoute(address: "/config/matter/made-up") == nil)
        #expect(MatterRoute(address: "/config/matter/options/more") == nil)
        #expect(MatterRoute(address: "/config/thread") == nil)
    }

    @Test func aRouteIsWrittenBackAsItsAddress() {
        #expect(MatterRoute.dashboard.address == "/config/matter/dashboard")
        #expect(MatterRoute.add.address == "/config/matter/add")
        #expect(MatterRoute.options.address == "/config/matter/options")
        #expect(MatterRoute.visualization.address == "/config/matter/visualization")
        for route in [MatterRoute.dashboard, .add, .options, .visualization] {
            #expect(MatterRoute(address: route.address) == route)
            #expect(IntegrationsRoute(address: route.address) == .matter(route))
        }
    }
}
