import Foundation

/// A change to the home's information (`Partial<ConfigUpdateValues>` of `config/core/update`):
/// only the fields that are set are sent, the others stay as the server has them.
public struct CoreConfigUpdate: Equatable, Sendable {
    public var locationName: String?
    public var latitude: Double?
    public var longitude: Double?
    public var elevation: Double?
    public var radius: Double?
    public var unitSystem: CoreUnitSystem?
    public var timeZone: String?
    public var currency: String?
    public var country: String?
    public var language: String?
    /// Whether the entities' units follow the new unit system.
    public var updateUnits: Bool?

    public init(
        locationName: String? = nil,
        latitude: Double? = nil,
        longitude: Double? = nil,
        elevation: Double? = nil,
        radius: Double? = nil,
        unitSystem: CoreUnitSystem? = nil,
        timeZone: String? = nil,
        currency: String? = nil,
        country: String? = nil,
        language: String? = nil,
        updateUnits: Bool? = nil
    ) {
        self.locationName = locationName
        self.latitude = latitude
        self.longitude = longitude
        self.elevation = elevation
        self.radius = radius
        self.unitSystem = unitSystem
        self.timeZone = timeZone
        self.currency = currency
        self.country = country
        self.language = language
        self.updateUnits = updateUnits
    }

    /// The fields `config/core/update` is sent with.
    public var value: HADashboardValue {
        var fields: [String: HADashboardValue] = [:]
        fields["location_name"] = locationName.map(HADashboardValue.string)
        fields["latitude"] = latitude.map(HADashboardValue.number)
        fields["longitude"] = longitude.map(HADashboardValue.number)
        fields["elevation"] = elevation.map(HADashboardValue.number)
        fields["radius"] = radius.map(HADashboardValue.number)
        fields["unit_system"] = unitSystem.map { .string($0.rawValue) }
        fields["time_zone"] = timeZone.map(HADashboardValue.string)
        fields["currency"] = currency.map(HADashboardValue.string)
        fields["country"] = country.map(HADashboardValue.string)
        fields["language"] = language.map(HADashboardValue.string)
        fields["update_units"] = updateUnits.map(HADashboardValue.bool)
        return .object(fields)
    }
}
