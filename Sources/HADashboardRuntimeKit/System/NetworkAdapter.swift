import Foundation

/// A network adapter of the server (`Adapter`), with its addresses.
public struct NetworkAdapter: Identifiable, Equatable, Sendable {
    public var name: String
    public var isEnabled: Bool
    /// Whether it is one Home Assistant picks when the adapters are picked automatically.
    public var isDefault: Bool
    /// Its addresses with their prefix: `192.0.2.10/24`.
    public var addresses: [String]

    public var id: String {
        name
    }

    public init(name: String, isEnabled: Bool = true, isDefault: Bool = false, addresses: [String] = []) {
        self.name = name
        self.isEnabled = isEnabled
        self.isDefault = isDefault
        self.addresses = addresses
    }

    /// An adapter of a `network` answer; `nil` without a name.
    public init?(value: HADashboardValue) {
        guard let name = value["name"]?.stringValue else {
            return nil
        }
        func addresses(_ key: String) -> [String] {
            (value[key]?.arrayValue ?? []).compactMap { address in
                guard let text = address["address"]?.stringValue else {
                    return nil
                }
                return address["network_prefix"]?.intValue.map { "\(text)/\($0)" } ?? text
            }
        }
        self.init(
            name: name,
            isEnabled: value["enabled"]?.boolValue ?? false,
            isDefault: value["default"]?.boolValue ?? false,
            addresses: addresses("ipv4") + addresses("ipv6")
        )
    }
}
