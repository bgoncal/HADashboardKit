import Foundation

/// A device the Supervisor sees attached to the server (`HassioHardwareInfo`'s device).
public struct HardwareDevice: Identifiable, Equatable, Sendable {
    public var name: String
    public var subsystem: String
    public var devicePath: String
    /// Its stable paths (`/dev/serial/by-id/…`).
    public var links: [String]
    public var attributes: [String: String]

    public var id: String {
        devicePath
    }

    public init(
        name: String,
        subsystem: String,
        devicePath: String,
        links: [String] = [],
        attributes: [String: String] = [:]
    ) {
        self.name = name
        self.subsystem = subsystem
        self.devicePath = devicePath
        self.links = links
        self.attributes = attributes
    }

    /// A device of the Supervisor's `/hardware/info`; `nil` without a path.
    public init?(value: HADashboardValue) {
        guard let path = value["dev_path"]?.stringValue else {
            return nil
        }
        self.init(
            name: value["name"]?.stringValue ?? path,
            subsystem: value["subsystem"]?.stringValue ?? "",
            devicePath: path,
            links: value["by_id"]?.stringValue.map { [$0] } ?? [],
            attributes: (value["attributes"]?.objectValue ?? [:]).compactMapValues(\.stringValue)
        )
    }
}
