import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// The Z-Wave panel's addresses, as `zwave_js-config-router` reads them.
struct ZWaveJSRouteTests {
    @Test func thePanelWithoutANetworkIsThePicker() {
        #expect(ZWaveJSRoute(address: "/config/zwave_js") == .picker)
        #expect(ZWaveJSRoute(address: "/config/zwave_js/picker") == .picker)
        // "Make sure that we have a config entry in the URL before rendering other pages."
        #expect(ZWaveJSRoute(address: "/config/zwave_js/dashboard") == .picker)
        #expect(ZWaveJSRoute(address: "/config/zwave_js/logs") == .picker)
        #expect(ZWaveJSRoute(address: "/config/zwave_js/node_config/abc") == .picker)
    }

    @Test func thePanelWithANetworkIsItsDashboard() {
        #expect(ZWaveJSRoute(address: "/config/zwave_js?config_entry=01X") == .dashboard(configEntry: "01X"))
        #expect(ZWaveJSRoute(address: "/config/zwave_js/picker?config_entry=01X") == .dashboard(configEntry: "01X"))
        #expect(ZWaveJSRoute(address: "/config/zwave_js/dashboard?config_entry=01X") == .dashboard(configEntry: "01X"))
    }

    @Test func everyPageIsReadWithItsNetwork() {
        let pages: [(String, ZWaveJSRoute)] = [
            ("/config/zwave_js/add?config_entry=01X", .add(configEntry: "01X")),
            ("/config/zwave_js/statistics?config_entry=01X", .statistics(configEntry: "01X")),
            ("/config/zwave_js/logs?config_entry=01X", .logs(configEntry: "01X")),
            ("/config/zwave_js/provisioned?config_entry=01X", .provisioned(configEntry: "01X")),
            ("/config/zwave_js/network-info?config_entry=01X", .networkInfo(configEntry: "01X")),
            ("/config/zwave_js/options?config_entry=01X", .options(configEntry: "01X")),
            ("/config/zwave_js/visualization?config_entry=01X", .visualization(configEntry: "01X")),
            (
                "/config/zwave_js/node_config/4f2a?config_entry=01X",
                .nodeConfig(deviceId: "4f2a", configEntry: "01X")
            ),
        ]
        for (address, route) in pages {
            #expect(ZWaveJSRoute(address: address) == route)
            #expect(route.address == address)
            #expect(route.configEntry == "01X")
        }
    }

    @Test func whatIsWrittenIsReadBack() {
        #expect(ZWaveJSRoute.picker.address == "/config/zwave_js/picker")
        #expect(ZWaveJSRoute.picker.configEntry == nil)
        #expect(ZWaveJSRoute.dashboard(configEntry: "01X").address == "/config/zwave_js/dashboard?config_entry=01X")
        for route in [ZWaveJSRoute.picker, .dashboard(configEntry: "a b"), .nodeConfig(deviceId: "d", configEntry: "e")] {
            #expect(ZWaveJSRoute(address: route.address) == route)
        }
        #expect(IntegrationsRoute(address: "/config/zwave_js/logs?config_entry=1") == .zwaveJS(.logs(configEntry: "1")))
    }

    @Test func otherAddressesAreNotRead() {
        #expect(ZWaveJSRoute(address: "/config/zwave_js/made-up?config_entry=1") == nil)
        #expect(ZWaveJSRoute(address: "/config/zwave_js/logs/more?config_entry=1") == nil)
        #expect(ZWaveJSRoute(address: "/config/zwave_js/node_config?config_entry=1") == nil)
        #expect(ZWaveJSRoute(address: "/config/zwave_js/node_config/a/b?config_entry=1") == nil)
        #expect(ZWaveJSRoute(address: "/config/zha") == nil)
    }
}
