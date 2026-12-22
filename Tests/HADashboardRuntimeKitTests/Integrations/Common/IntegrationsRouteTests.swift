import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// The addresses of the connectivity list and of each panel's first page.
struct IntegrationsRouteTests {
    @Test func theConnectivityListIsRead() {
        #expect(IntegrationsRoute(address: "/config/connectivity") == .connectivity)
        #expect(IntegrationsRoute.connectivity.address == "/config/connectivity")
    }

    @Test(arguments: [
        "/config/zha", "/config/zwave_js", "/config/matter", "/config/thread", "/config/bluetooth", "/config/mqtt",
        "/config/lorawan", "/config/infrared", "/config/radio-frequency", "/config/serial", "/config/modbus",
    ])
    func everyPanelsOwnAddressIsAPage(_ address: String) throws {
        let route = try #require(IntegrationsRoute(address: address))
        // What is written back is read as the same page.
        #expect(IntegrationsRoute(address: route.address) == route)
    }

    @Test func anAddressThatIsNoneOfThesePagesIsNotRead() {
        #expect(IntegrationsRoute(address: "/config/integrations") == nil)
        #expect(IntegrationsRoute(address: "/config/zha/made-up") == nil)
        #expect(IntegrationsRoute(address: "/config/connectivity/more") == nil)
        #expect(IntegrationsRoute(address: "/knx") == nil)
        #expect(IntegrationsRoute(address: "") == nil)
    }
}
