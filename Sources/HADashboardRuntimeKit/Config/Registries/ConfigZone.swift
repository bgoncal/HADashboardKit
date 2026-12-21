import Foundation

/// A zone set up in the interface (`Zone` of `zone/list`).
public struct ConfigZone: Identifiable, Equatable, Sendable {
    public let id: String
    public let name: String
    public let icon: String?
    public let latitude: Double
    public let longitude: Double
    /// In metres.
    public let radius: Double?
    /// Used for automations only: nobody is said to be in it.
    public let isPassive: Bool

    public init(
        id: String,
        name: String,
        icon: String? = nil,
        latitude: Double = 0,
        longitude: Double = 0,
        radius: Double? = nil,
        isPassive: Bool = false
    ) {
        self.id = id
        self.name = name
        self.icon = icon
        self.latitude = latitude
        self.longitude = longitude
        self.radius = radius
        self.isPassive = isPassive
    }

    public init?(value: HADashboardValue) {
        guard let id = value["id"]?.stringValue else {
            return nil
        }
        self.init(
            id: id,
            name: value["name"]?.stringValue ?? id,
            icon: value["icon"]?.stringValue,
            latitude: value["latitude"]?.doubleValue ?? 0,
            longitude: value["longitude"]?.doubleValue ?? 0,
            radius: value["radius"]?.doubleValue,
            isPassive: value["passive"]?.boolValue ?? false
        )
    }

    /// Reads the reply to `zone/list`, sorted by name as the zones page sorts them.
    public static func list(from value: HADashboardValue) -> [ConfigZone] {
        (value.arrayValue ?? []).compactMap(ConfigZone.init(value:))
            .sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
    }
}
