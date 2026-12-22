import HADashboardRuntimeKit
import Testing

/// `src/common/string/is_ip_address.ts` and `is_hostname.ts`.
@Suite
struct NetworkAddressRulesTests {
    @Test
    func addresses() {
        #expect(NetworkAddressRules.isIPv4Address("192.168.1.1"))
        #expect(!NetworkAddressRules.isIPv4Address("300.1.1.1"))
        #expect(!NetworkAddressRules.isIPv4Address("192.168.01.1"))
        #expect(!NetworkAddressRules.isIPv4Address("fe80::1"))
        #expect(NetworkAddressRules.isAddress("fe80::85d:e82c:9446:7995"))
        #expect(NetworkAddressRules.isAddress("::1"))
        #expect(NetworkAddressRules.isAddress("10.0.0.1"))
        #expect(!NetworkAddressRules.isAddress("10.0.0.0/8"))
        #expect(!NetworkAddressRules.isAddress("homeassistant"))
    }

    @Test
    func networks() {
        #expect(NetworkAddressRules.isAddressOrNetwork("192.168.1.0/24"))
        #expect(NetworkAddressRules.isAddressOrNetwork("172.30.33.2"))
        #expect(NetworkAddressRules.isAddressOrNetwork("fd00::/8"))
        #expect(!NetworkAddressRules.isAddressOrNetwork("192.168.1.0/33"))
        #expect(!NetworkAddressRules.isAddressOrNetwork("fd00::/129"))
        #expect(!NetworkAddressRules.isAddressOrNetwork("proxy.local"))
    }

    @Test
    func hostnames() {
        #expect(NetworkAddressRules.isAddressOrHostname("localhost"))
        #expect(NetworkAddressRules.isAddressOrHostname("homeassistant.lan"))
        #expect(NetworkAddressRules.isAddressOrHostname("0.0.0.0"))
        #expect(NetworkAddressRules.isAddressOrHostname("::"))
        // A mistyped address is no host name: its last label is all digits.
        #expect(!NetworkAddressRules.isAddressOrHostname("300.1.1.1"))
        #expect(!NetworkAddressRules.isAddressOrHostname("home_assistant"))
        #expect(!NetworkAddressRules.isAddressOrHostname("homeassistant.lan."))
        #expect(!NetworkAddressRules.isAddressOrHostname("-home"))
    }
}
