import Foundation

/// A device the DHCP browser lists (`DHCPDiscoveryData`): what was seen of it on the network.
public struct DHCPDiscovery: DiscoveryItem {
    public let macAddress: String
    public let hostname: String
    public let ipAddress: String
    public let value: HADashboardValue

    public var id: String { macAddress }

    public init?(value: HADashboardValue) {
        guard let macAddress = Self.id(in: value) else {
            return nil
        }
        self.macAddress = macAddress
        self.hostname = value["hostname"]?.stringValue ?? ""
        self.ipAddress = value["ip_address"]?.stringValue ?? ""
        self.value = value
    }

    /// Devices are told apart by their MAC address.
    public static func id(in value: HADashboardValue) -> String? {
        value["mac_address"]?.stringValue
    }

    /// What the table's search reads: every column.
    public var searchText: [String] {
        [macAddress, hostname, ipAddress]
    }
}
