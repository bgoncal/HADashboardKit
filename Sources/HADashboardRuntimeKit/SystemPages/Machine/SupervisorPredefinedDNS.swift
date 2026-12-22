import Foundation

/// The DNS services the interfaces form offers to add (`PREDEFINED_DNS`), each with its servers.
public enum SupervisorPredefinedDNS {
    /// The services for an IP version, in the frontend's order.
    public static func services(for version: SupervisorIPVersion) -> [(name: String, addresses: [String])] {
        switch version {
        case .ipv4:
            [
                ("Cloudflare", ["1.1.1.1", "1.0.0.1"]),
                ("Google", ["8.8.8.8", "8.8.4.4"]),
                ("Quad9", ["9.9.9.9", "149.112.112.112"]),
                ("NextDNS", ["45.90.28.0", "45.90.30.0"]),
                ("AdGuard", ["94.140.14.140", "94.140.14.141"]),
            ]
        case .ipv6:
            [
                ("Cloudflare", ["2606:4700:4700::1111", "2606:4700:4700::1001"]),
                ("Google", ["2001:4860:4860::8888", "2001:4860:4860::8844"]),
                ("Quad9", ["2620:fe::fe", "2620:fe::9"]),
                ("NextDNS", ["2a05:d014:a000::", "2a05:d014:a001::"]),
                // As the frontend has it.
                ("AdGuard", ["94.140.14.140", "94.140.14.141"]),
            ]
        }
    }

    /// The service a server belongs to, when it is one of them: what follows the field's label.
    public static func name(of nameserver: String, version: SupervisorIPVersion) -> String? {
        services(for: version).first { $0.addresses.contains(nameserver) }?.name
    }
}
