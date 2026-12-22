import HADashboardRuntimeKit
import Testing

@Suite
struct NetworkAdaptersSelectionTests {
    private static let network: HADashboardValue = [
        "adapters": [
            [
                "name": "end0", "index": 2, "enabled": true, "auto": true, "default": true,
                "ipv4": [["address": "192.0.2.10", "network_prefix": 24]],
                "ipv6": [["address": "fe80::1", "flowinfo": 0, "scope_id": 2, "network_prefix": 64]],
            ],
            [
                "name": "wlan0", "index": 3, "enabled": false, "auto": false, "default": false,
                "ipv4": [["address": "192.0.2.11", "network_prefix": 24]], "ipv6": [],
            ],
        ],
        "configured_adapters": [],
    ]

    @Test
    func readsTheAdapters() {
        let selection = NetworkAdaptersSelection(value: Self.network)
        #expect(selection.adapters.map(\.name) == ["end0", "wlan0"])
        #expect(selection.adapters[0].isAuto)
        #expect(selection.adapters[0].isDefault)
        #expect(selection.adapters[0].addresses == ["192.0.2.10/24", "fe80::1/64"])
        #expect(selection.adapters[0].addressList == "192.0.2.10/24, fe80::1/64")
        #expect(selection.isAutoConfigured)
        #expect(!selection.listsAdapters)
        #expect(selection.detected == "end0 (192.0.2.10/24, fe80::1/64)")
    }

    @Test
    func untickingAutoconfigureTicksTheDefaultAdapter() {
        var selection = NetworkAdaptersSelection(value: Self.network)
        selection.setAutoConfigured(false)
        #expect(selection.configuredAdapters == ["end0"])
        #expect(selection.listsAdapters)
        #expect(!selection.isAutoConfigured)
        selection.setUsed(true, adapter: "wlan0")
        selection.setUsed(true, adapter: "wlan0")
        #expect(selection.configuredAdapters == ["end0", "wlan0"])
        selection.setUsed(false, adapter: "end0")
        #expect(selection.configuredAdapters == ["wlan0"])
        #expect(selection.isUsed(selection.adapters[1]))
        selection.setAutoConfigured(true)
        #expect(selection.configuredAdapters.isEmpty)
        #expect(!selection.listsAdapters)
    }

    @Test
    func withoutADefaultAdapterTheListOnlyOpens() {
        var selection = NetworkAdaptersSelection(adapters: [NetworkAdapterChoice(name: "en0")])
        selection.setAutoConfigured(false)
        #expect(selection.configuredAdapters.isEmpty)
        #expect(selection.listsAdapters)
    }

    @Test
    func keepsOnlyTheSupervisorsInterfaces() {
        let selection = NetworkAdaptersSelection(value: Self.network)
        #expect(selection.keeping(interfaces: ["end0"]).adapters.map(\.name) == ["end0"])
        #expect(selection.keeping(interfaces: []).adapters.count == 2)
    }

    @Test
    func anAdapterNeedsAName() {
        #expect(NetworkAdapterChoice(value: ["index": 1]) == nil)
    }
}
