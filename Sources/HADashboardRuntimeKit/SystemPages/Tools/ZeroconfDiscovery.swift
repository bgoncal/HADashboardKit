import Foundation

/// A service the Zeroconf browser lists (`ZeroconfDiscoveryData`): what it announced over mDNS.
public struct ZeroconfDiscovery: DiscoveryItem {
    /// The service's full name (`Kitchen._airplay._tcp.local.`).
    public let fullName: String
    /// The service's type (`_airplay._tcp.local.`).
    public let type: String
    public let port: Int?
    public let properties: [String: HADashboardValue]
    public let ipAddresses: [String]
    public let value: HADashboardValue

    public var id: String { fullName }

    public init?(value: HADashboardValue) {
        guard let fullName = Self.id(in: value) else {
            return nil
        }
        self.fullName = fullName
        self.type = value["type"]?.stringValue ?? ""
        self.port = value["port"]?.intValue
        self.properties = value["properties"]?.objectValue ?? [:]
        self.ipAddresses = value["ip_addresses"]?.stringArrayValue ?? []
        self.value = value
    }

    /// Services are told apart by their full name.
    public static func id(in value: HADashboardValue) -> String? {
        value["name"]?.stringValue
    }

    /// The name as the table shows it: without the type and the dot before it
    /// (`data.name.slice(0, -data.type.length - 1)`).
    public var name: String {
        let cut = type.count + 1
        return fullName.count > cut ? String(fullName.dropLast(cut)) : fullName
    }

    /// What the table's search reads: every column.
    public var searchText: [String] {
        [name, type, ipAddresses.joined(separator: ", "), port.map(String.init) ?? ""]
    }
}
