import Foundation

/// An interface's address as the Supervisor writes it, `192.0.2.10/24`, and as the form shows it:
/// the address and, for IPv4, its netmask (`parseAddress`, `formatAddress`, `cidrToNetmask`,
/// `netmaskToCidr` of `src/data/hassio/network.ts`).
public enum SupervisorNetworkAddress {
    /// The address, its netmask and its prefix length, of `address/prefix`.
    public static func parse(_ address: String) -> (ip: String, mask: String?, prefix: String?) {
        let parts = address.split(separator: "/", maxSplits: 1, omittingEmptySubsequences: false).map(String.init)
        let ip = parts.first ?? ""
        let prefix = parts.count > 1 ? parts[1] : nil
        return (ip, prefix.flatMap { netmask(prefix: $0, isIPv6: ip.contains(":")) }, prefix)
    }

    /// `ip/prefix`, the prefix counted from a netmask.
    public static func format(ip: String, mask: String) -> String {
        "\(ip)/\(prefix(netmask: mask))"
    }

    /// The netmask of a prefix length: `24` is `255.255.255.0`.
    public static func netmask(prefix: String, isIPv6: Bool = false) -> String? {
        guard let bits = Int(prefix), bits >= 0, bits <= (isIPv6 ? 128 : 32) else {
            return nil
        }
        if isIPv6 {
            let full = bits / 16
            let remaining = bits % 16
            var groups = Array(repeating: "ffff", count: full)
            if remaining > 0 {
                groups.append(String((0xFFFF << (16 - remaining)) & 0xFFFF, radix: 16))
            }
            groups += Array(repeating: "0", count: max(8 - groups.count, 0))
            return groups.joined(separator: ":")
        }
        let mask: UInt32 = bits == 0 ? 0 : ~UInt32(0) << UInt32(32 - bits)
        return [24, 16, 8, 0].map { String((mask >> UInt32($0)) & 255) }.joined(separator: ".")
    }

    /// The prefix length of a netmask: the bits set in it.
    public static func prefix(netmask: String) -> Int {
        let isIPv6 = netmask.contains(":")
        return netmask.split(separator: isIPv6 ? ":" : ".").reduce(0) { count, group in
            count + (Int(group, radix: isIPv6 ? 16 : 10)?.nonzeroBitCount ?? 0)
        }
    }
}
