import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// The Bluetooth panel's addresses (`bluetooth-config-dashboard-router`).
struct BluetoothRouteTests {
    @Test func everyPageIsRead() {
        #expect(BluetoothRoute(address: "/config/bluetooth") == .dashboard)
        #expect(BluetoothRoute(address: "/config/bluetooth/dashboard") == .dashboard)
        #expect(BluetoothRoute(address: "/config/bluetooth/adapter-info") == .adapterInfo)
        #expect(BluetoothRoute(address: "/config/bluetooth/advertisement-monitor")
            == .advertisementMonitor(address: nil))
        #expect(BluetoothRoute(address: "/config/bluetooth/connection-monitor") == .connectionMonitor(source: nil))
        #expect(BluetoothRoute(address: "/config/bluetooth/visualization") == .visualization)
    }

    @Test func theMonitorsReadTheirSearch() {
        // As the adapters' rows link: `/config/bluetooth/connection-monitor?source=${btAddress}`.
        #expect(BluetoothRoute(address: "/config/bluetooth/connection-monitor?source=00:1A:7D:DA:71:13")
            == .connectionMonitor(source: "00:1A:7D:DA:71:13"))
        #expect(BluetoothRoute(address: "/config/bluetooth/advertisement-monitor?address=A4%3AC1%3A38%3A5B%3A0F%3A21")
            == .advertisementMonitor(address: "A4:C1:38:5B:0F:21"))
        #expect(BluetoothRoute(address: "/config/bluetooth/connection-monitor?source=") == .connectionMonitor(source: nil))
    }

    @Test func anAddressIsWrittenBackAndReadTheSame() {
        let routes: [BluetoothRoute] = [
            .dashboard, .adapterInfo, .advertisementMonitor(address: nil),
            .advertisementMonitor(address: "A4:C1:38:5B:0F:21"), .connectionMonitor(source: nil),
            .connectionMonitor(source: "00:1A:7D:DA:71:13"), .visualization,
        ]
        for route in routes {
            #expect(BluetoothRoute(address: route.address) == route)
            #expect(IntegrationsRoute(address: route.address) == .bluetooth(route))
        }
        #expect(BluetoothRoute.adapterInfo.address == "/config/bluetooth/adapter-info")
        #expect(BluetoothRoute.connectionMonitor(source: "00:1A:7D:DA:71:13").address
            == "/config/bluetooth/connection-monitor?source=00:1A:7D:DA:71:13")
    }

    @Test func otherAddressesAreNotRead() {
        #expect(BluetoothRoute(address: "/config/bluetooth/made-up") == nil)
        #expect(BluetoothRoute(address: "/config/bluetooth/adapter-info/more") == nil)
        #expect(BluetoothRoute(address: "/config/mqtt") == nil)
    }
}
