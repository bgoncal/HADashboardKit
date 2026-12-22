import Foundation

/// What the network forms take for an IP address, a network or a host name, as the frontend's
/// patterns do (`src/common/string/is_ip_address.ts`, `is_hostname.ts`).
public enum NetworkAddressRules {
    private static let octet = "(?:25[0-5]|2[0-4][0-9]|1[0-9]{2}|[1-9]?[0-9])"
    private static let ipv4 = "(?:\(octet)\\.){3}\(octet)"
    private static let h16 = "[0-9a-fA-F]{1,4}"
    private static let ls32 = "(?:\(h16):\(h16)|\(ipv4))"
    private static let ipv6 = "(?:" + [
        "(?:\(h16):){6}\(ls32)",
        "::(?:\(h16):){5}\(ls32)",
        "(?:\(h16))?::(?:\(h16):){4}\(ls32)",
        "(?:(?:\(h16):){0,1}\(h16))?::(?:\(h16):){3}\(ls32)",
        "(?:(?:\(h16):){0,2}\(h16))?::(?:\(h16):){2}\(ls32)",
        "(?:(?:\(h16):){0,3}\(h16))?::\(h16):\(ls32)",
        "(?:(?:\(h16):){0,4}\(h16))?::\(ls32)",
        "(?:(?:\(h16):){0,5}\(h16))?::\(h16)",
        "(?:(?:\(h16):){0,6}\(h16))?::",
    ].joined(separator: "|") + ")"
    private static let ipv4Prefix = "(?:3[0-2]|[12]?[0-9])"
    private static let ipv6Prefix = "(?:12[0-8]|1[01][0-9]|[1-9]?[0-9])"
    private static let label = "[a-zA-Z0-9](?:[a-zA-Z0-9\\-]{0,61}[a-zA-Z0-9])?"

    /// `IP_ADDRESS_PATTERN`: an IPv4 or IPv6 address.
    public static let addressPattern = "\(ipv4)|\(ipv6)"
    /// `IP_ADDRESS_OR_NETWORK_PATTERN`: an address, with a CIDR prefix or not.
    public static let addressOrNetworkPattern = "\(ipv4)(?:/\(ipv4Prefix))?|\(ipv6)(?:/\(ipv6Prefix))?"
    /// `HOSTNAME_PATTERN`: dot-separated RFC 1123 labels, the last one not all digits.
    public static let hostnamePattern = "(?:\(label)\\.)*(?!\\d+$)\(label)"

    /// Whether the whole of a text matches a pattern, as an HTML `pattern` attribute checks it.
    public static func matches(_ text: String, pattern: String) -> Bool {
        text.range(of: "^(?:\(pattern))$", options: .regularExpression) != nil
    }

    /// `isIPAddress`: an IPv4 address.
    public static func isIPv4Address(_ text: String) -> Bool {
        matches(text, pattern: ipv4)
    }

    public static func isAddress(_ text: String) -> Bool {
        matches(text, pattern: addressPattern)
    }

    public static func isAddressOrNetwork(_ text: String) -> Bool {
        matches(text, pattern: addressOrNetworkPattern)
    }

    /// What the HTTP server can be told to listen on: an address or a host name.
    public static func isAddressOrHostname(_ text: String) -> Bool {
        matches(text, pattern: "\(addressPattern)|\(hostnamePattern)")
    }
}
