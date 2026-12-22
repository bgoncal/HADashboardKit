import Foundation

/// A network adapter of the server as the adapters card lists it (`Adapter` of `network`): its
/// name, whether Home Assistant picks it by itself, whether it is the default one, and its
/// addresses with their prefix.
public struct NetworkAdapterChoice: Identifiable, Equatable, Sendable {
    public var name: String
    /// Whether it is among the adapters Home Assistant detects and uses when left to configure
    /// itself (`auto`).
    public var isAuto: Bool
    /// Whether it carries the default route (`default`): the one picked first by hand.
    public var isDefault: Bool
    /// `192.0.2.10/24`, IPv4 first.
    public var addresses: [String]

    public var id: String {
        name
    }

    public init(name: String, isAuto: Bool = false, isDefault: Bool = false, addresses: [String] = []) {
        self.name = name
        self.isAuto = isAuto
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
            isAuto: value["auto"]?.boolValue ?? false,
            isDefault: value["default"]?.boolValue ?? false,
            addresses: addresses("ipv4") + addresses("ipv6")
        )
    }

    /// The addresses on one line, as `ha-network` writes them.
    public var addressList: String {
        addresses.joined(separator: ", ")
    }
}
