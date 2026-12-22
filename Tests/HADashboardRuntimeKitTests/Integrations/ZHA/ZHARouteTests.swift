import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// The Zigbee panel's addresses (`zha-config-dashboard-router.ts`).
struct ZHARouteTests {
    @Test(arguments: [
        ("/config/zha", ZHARoute.dashboard),
        ("/config/zha/dashboard", .dashboard),
        ("/config/zha/add", .add(viaIEEE: nil)),
        ("/config/zha/add/00:0d:6f:00:0a:90:69:e7", .add(viaIEEE: "00:0d:6f:00:0a:90:69:e7")),
        ("/config/zha/groups", .groups),
        ("/config/zha/group/3", .group(id: 3)),
        ("/config/zha/group-add", .addGroup),
        ("/config/zha/device/00:0d:6f:00:0a:90:69:e7", .device(ieee: "00:0d:6f:00:0a:90:69:e7", tab: nil)),
        ("/config/zha/device/00:0d:6f:00:0a:90:69:e7/bindings", .device(ieee: "00:0d:6f:00:0a:90:69:e7", tab: .bindings)),
        ("/config/zha/device/00:0d:6f:00:0a:90:69:e7/neighbors", .device(ieee: "00:0d:6f:00:0a:90:69:e7", tab: .neighbors)),
        ("/config/zha/visualization", .visualization(deviceId: nil)),
        ("/config/zha/visualization/abc123", .visualization(deviceId: "abc123")),
        ("/config/zha/options", .options),
        ("/config/zha/network-info", .networkInfo),
        ("/config/zha/network-health", .networkHealth),
        ("/config/zha/section/zha_alarm_options", .section(id: "zha_alarm_options")),
    ])
    func anAddressIsRead(_ address: String, _ route: ZHARoute) {
        #expect(ZHARoute(address: address) == route)
        #expect(IntegrationsRoute(address: address) == .zha(route))
        // What is written back is read as the same page.
        #expect(ZHARoute(address: route.address) == route)
    }

    @Test func theAddressesAreWrittenAsTheFrontendWritesThem() {
        #expect(ZHARoute.dashboard.address == "/config/zha/dashboard")
        #expect(ZHARoute.group(id: 3).address == "/config/zha/group/3")
        #expect(ZHARoute.device(ieee: "00:0d:6f:00:0a:90:69:e7", tab: nil).address
            == "/config/zha/device/00:0d:6f:00:0a:90:69:e7")
        #expect(ZHARoute.device(ieee: "00:0d:6f:00:0a:90:69:e7", tab: .signature).address
            == "/config/zha/device/00:0d:6f:00:0a:90:69:e7/signature")
        // A tab the page does not have opens the clusters, as the frontend's does.
        #expect(ZHARoute(address: "/config/zha/device/00:0d/made-up") == .device(ieee: "00:0d", tab: .clusters))
        #expect(ZHARoute.add(viaIEEE: nil).address == "/config/zha/add")
        #expect(ZHARoute.networkInfo.address == "/config/zha/network-info")
    }

    @Test func whatIsNoPageIsNotRead() {
        #expect(ZHARoute(address: "/config/zha/group/abc") == nil)
        #expect(ZHARoute(address: "/config/zha/group") == nil)
        #expect(ZHARoute(address: "/config/zha/device") == nil)
        #expect(ZHARoute(address: "/config/zha/options/more") == nil)
        #expect(ZHARoute(address: "/config/zwave_js") == nil)
    }
}
