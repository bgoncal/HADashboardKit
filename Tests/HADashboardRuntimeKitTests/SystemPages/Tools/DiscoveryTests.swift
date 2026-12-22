import HADashboardRuntimeKit
import Testing

/// The discovery browsers' stores and rows, against `src/data/{dhcp,ssdp,zeroconf}.ts` and the
/// three `*-config-panel.ts`.
@Suite
struct DiscoveryTests {
    @Test
    func subscriptionsAreTheFrontends() {
        #expect(SystemPagesSubscription.dhcpDiscovery.call == .read("dhcp/subscribe_discovery"))
        #expect(SystemPagesSubscription.ssdpDiscovery.call == .read("ssdp/subscribe_discovery"))
        #expect(SystemPagesSubscription.zeroconfDiscovery.call == .read("zeroconf/subscribe_discovery"))
        #expect(SystemPagesSubscription.dhcpDiscovery.call.key == "dhcp/subscribe_discovery")
    }

    @Test
    func addAppendsOrReplaces() {
        var list = DiscoveryList<DHCPDiscovery>()
        list.apply(["add": [["mac_address": "AA", "hostname": "a", "ip_address": "1.1.1.1"]]])
        list.apply(["add": [
            ["mac_address": "BB", "hostname": "b", "ip_address": "1.1.1.2"],
            ["mac_address": "AA", "hostname": "a2", "ip_address": "1.1.1.3"],
        ]])
        #expect(list.items.map(\.macAddress) == ["AA", "BB"])
        #expect(list.items.first?.hostname == "a2")
        #expect(list.items.first?.ipAddress == "1.1.1.3")
    }

    @Test
    func changeOnlyReplacesWhatIsKnown() {
        var list = DiscoveryList<DHCPDiscovery>()
        list.apply(["add": [["mac_address": "AA", "hostname": "a", "ip_address": "1.1.1.1"]]])
        list.apply(["change": [
            ["mac_address": "AA", "hostname": "changed", "ip_address": "1.1.1.1"],
            ["mac_address": "CC", "hostname": "unknown", "ip_address": "1.1.1.9"],
        ]])
        #expect(list.items.map(\.hostname) == ["changed"])
    }

    @Test
    func removeDropsByIdentity() {
        var dhcp = DiscoveryList<DHCPDiscovery>()
        dhcp.apply(["add": [
            ["mac_address": "AA", "hostname": "a", "ip_address": "1"],
            ["mac_address": "BB", "hostname": "b", "ip_address": "2"],
        ]])
        dhcp.apply(["remove": [["mac_address": "AA"]]])
        #expect(dhcp.items.map(\.macAddress) == ["BB"])

        var ssdp = DiscoveryList<SSDPDiscovery>()
        ssdp.apply(["add": [
            ["ssdp_st": "upnp:rootdevice", "ssdp_location": "http://a", "ssdp_usn": "u1"],
            ["ssdp_st": "upnp:rootdevice", "ssdp_location": "http://b", "ssdp_usn": "u2"],
            ["ssdp_st": "urn:x", "ssdp_location": .null, "ssdp_usn": "u3"],
        ]])
        ssdp.apply(["remove": [
            ["ssdp_st": "upnp:rootdevice", "ssdp_location": "http://a"],
            ["ssdp_st": "urn:x", "ssdp_location": .null],
        ]])
        #expect(ssdp.items.map(\.usn) == ["u2"])

        var zeroconf = DiscoveryList<ZeroconfDiscovery>()
        zeroconf.apply(["add": [["name": "A._http._tcp.local.", "type": "_http._tcp.local."]]])
        zeroconf.apply(["remove": [["name": "A._http._tcp.local."]]])
        #expect(zeroconf.items.isEmpty)
    }

    @Test
    func anSSDPDeviceIsNamedByItsUSNWhenItHasNoName() {
        let unnamed = SSDPDiscovery(value: ["ssdp_st": "urn:x", "ssdp_usn": "uuid:1::urn:x", "name": .null])
        #expect(unnamed?.name == "uuid:1::urn:x")
        #expect(unnamed?.id == "urn:x")
        #expect(unnamed?.location == nil)
        let named = SSDPDiscovery(value: [
            "ssdp_st": "upnp:rootdevice",
            "ssdp_usn": "uuid:2",
            "name": "Bridge",
            "ssdp_location": "http://192.168.1.20/description.xml",
            "ssdp_headers": ["ST": "upnp:rootdevice"],
            "upnp": ["friendlyName": "Bridge", "serviceList": ["service": [:]]],
        ])
        #expect(named?.name == "Bridge")
        #expect(named?.id == "upnp:rootdevice|http://192.168.1.20/description.xml")
        #expect(named?.headers == ["ST": "upnp:rootdevice"])
        #expect(named?.upnp["friendlyName"] == "Bridge")
        #expect(SSDPDiscovery(value: ["name": "No target"]) == nil)
    }

    @Test
    func aZeroconfServiceIsNamedWithoutItsType() {
        let service = ZeroconfDiscovery(value: [
            "name": "Kitchen._airplay._tcp.local.",
            "type": "_airplay._tcp.local.",
            "port": 7000,
            "properties": ["model": "X"],
            "ip_addresses": ["192.168.1.31", "fe80::1"],
        ])
        #expect(service?.name == "Kitchen")
        #expect(service?.id == "Kitchen._airplay._tcp.local.")
        #expect(service?.port == 7000)
        #expect(service?.ipAddresses == ["192.168.1.31", "fe80::1"])
        #expect(service?.searchText == ["Kitchen", "_airplay._tcp.local.", "192.168.1.31, fe80::1", "7000"])
        #expect(ZeroconfDiscovery(value: ["type": "_x"]) == nil)
    }

    @Test
    func searchFindsEveryWordInSomeColumn() {
        let columns = ["B8:27:EB:12:34:56", "octopi", "192.168.1.42"]
        #expect(DiscoverySearch.matches("", in: columns))
        #expect(DiscoverySearch.matches("b8:27", in: columns))
        #expect(DiscoverySearch.matches("OCTO 192.168", in: columns))
        #expect(!DiscoverySearch.matches("octo hue", in: columns))
    }

    @Test
    func aValueIsCopiedAsJSON() {
        // Written as a dictionary: a literal of the value's own drops the nulls.
        let value = HADashboardValue.object([
            "name": "A \"b\"", "port": 80, "ok": true, "none": .null, "list": [1.5, "x"],
        ])
        #expect(ToolsJSON.string(value) == #"{"list":[1.5,"x"],"name":"A \"b\"","none":null,"ok":true,"port":80}"#)
    }
}
