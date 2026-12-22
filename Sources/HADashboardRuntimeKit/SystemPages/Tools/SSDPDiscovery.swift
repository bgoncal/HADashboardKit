import Foundation

/// A device the SSDP browser lists (`SSDPDiscoveryData`): what it announced over SSDP, and what
/// its UPnP description says.
public struct SSDPDiscovery: DiscoveryItem {
    /// The device's name, or its USN when it has none (the table's `row.name || row.ssdp_usn`).
    public let name: String
    public let usn: String
    /// The search target (`ssdp_st`).
    public let searchTarget: String
    /// The address of the device's description (`ssdp_location`).
    public let location: String?
    /// The SSDP headers, by name.
    public let headers: [String: HADashboardValue]
    /// The UPnP description, by name; a value can be a mapping, shown as raw data.
    public let upnp: [String: HADashboardValue]
    public let value: HADashboardValue

    public let id: String

    public init?(value: HADashboardValue) {
        guard let id = Self.id(in: value), let searchTarget = value["ssdp_st"]?.stringValue else {
            return nil
        }
        self.id = id
        self.searchTarget = searchTarget
        self.usn = value["ssdp_usn"]?.stringValue ?? ""
        self.name = value["name"]?.stringValue.flatMap { $0.isEmpty ? nil : $0 } ?? usn
        self.location = value["ssdp_location"]?.stringValue
        self.headers = value["ssdp_headers"]?.objectValue ?? [:]
        self.upnp = value["upnp"]?.objectValue ?? [:]
        self.value = value
    }

    /// Devices are told apart by their search target and location: `ssdp_st|ssdp_location`, the
    /// location left out when there is none.
    public static func id(in value: HADashboardValue) -> String? {
        guard let searchTarget = value["ssdp_st"]?.stringValue else {
            return nil
        }
        return [searchTarget, value["ssdp_location"]?.stringValue ?? ""].filter { !$0.isEmpty }
            .joined(separator: "|")
    }

    /// What the table's search reads: every column.
    public var searchText: [String] {
        [name, searchTarget, location ?? ""]
    }
}
