import Foundation

/// An NFC tag or QR code Home Assistant knows (`Tag` of `tag/list`).
public struct ConfigTag: Identifiable, Equatable, Sendable {
    public let id: String
    public let name: String?
    public let description: String?
    public let lastScanned: Date?
    /// The device that last scanned it.
    public let deviceId: String?

    public init(
        id: String,
        name: String? = nil,
        description: String? = nil,
        lastScanned: Date? = nil,
        deviceId: String? = nil
    ) {
        self.id = id
        self.name = name
        self.description = description
        self.lastScanned = lastScanned
        self.deviceId = deviceId
    }

    public init?(value: HADashboardValue) {
        guard let id = value["id"]?.stringValue else {
            return nil
        }
        self.init(
            id: id,
            name: value["name"]?.stringValue,
            description: value["description"]?.stringValue,
            lastScanned: ServerDate.date(value["last_scanned"]),
            deviceId: value["device_id"]?.stringValue
        )
    }

    /// Reads the reply to `tag/list`.
    public static func list(from value: HADashboardValue) -> [ConfigTag] {
        (value.arrayValue ?? []).compactMap(ConfigTag.init(value:))
    }

    /// What the tags page calls it: its name, else its id.
    public var displayName: String {
        name?.isEmpty == false ? name ?? id : id
    }
}
