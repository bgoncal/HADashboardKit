import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// The frontend's addresses, taken apart and written back.
struct IntegrationAddressTests {
    @Test func aPathIsSplitIntoItsParts() {
        let address = IntegrationAddress("/config/zha/group/3")
        #expect(address.components == ["config", "zha", "group", "3"])
        #expect(address.query.isEmpty)
        #expect(address.parts(underConfigPanel: "zha") == ["group", "3"])
        #expect(address.parts(underConfigPanel: "zwave_js") == nil)
    }

    @Test func thePanelsOwnAddressHasNoParts() {
        #expect(IntegrationAddress("/config/zha").parts(underConfigPanel: "zha") == [])
        #expect(IntegrationAddress("/config/zha/").parts(underConfigPanel: "zha") == [])
        #expect(IntegrationAddress("/config").parts(underConfigPanel: "zha") == nil)
    }

    @Test func theQueryIsReadAndDecoded() {
        let address = IntegrationAddress("/config/zwave_js/node_config/abc?config_entry=01%20X&historyBack=1#top")
        #expect(address.components == ["config", "zwave_js", "node_config", "abc"])
        #expect(address.query == ["config_entry": "01 X", "historyBack": "1"])
    }

    @Test func theServersOwnAddressIsDropped() {
        let address = IntegrationAddress("https://home.example.com:8123/config/matter/dashboard?config_entry=1")
        #expect(address.components == ["config", "matter", "dashboard"])
        #expect(address.query == ["config_entry": "1"])
    }

    @Test func anAddressIsWrittenBackWithItsQuerySorted() {
        #expect(IntegrationAddress.config("zha", "group", "3") == "/config/zha/group/3")
        #expect(IntegrationAddress.config("zwave_js", "dashboard", query: ["config_entry": "01X"])
            == "/config/zwave_js/dashboard?config_entry=01X")
        #expect(IntegrationAddress.config("zwave_js", "dashboard", query: ["config_entry": nil])
            == "/config/zwave_js/dashboard")
        #expect(IntegrationAddress(components: ["config", "zha", "device", "00:11:22"], query: ["b": "2 3", "a": "1"])
            .address == "/config/zha/device/00:11:22?a=1&b=2%203")
    }

    @Test func whatIsWrittenIsReadBackTheSame() {
        let address = IntegrationAddress(components: ["config", "mqtt", "a b"], query: ["topic": "home/+/state&x=1"])
        #expect(IntegrationAddress(address.address) == address)
    }
}
