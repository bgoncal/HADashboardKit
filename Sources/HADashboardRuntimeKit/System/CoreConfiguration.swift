import Foundation

/// How the server is set up, from `get_config`: what the home information and about pages show.
public struct CoreConfiguration: Equatable, Sendable {
    public var locationName: String?
    public var latitude: Double?
    public var longitude: Double?
    /// In meters.
    public var elevation: Double?
    public var timeZone: String?
    /// Whether temperatures are in Celsius and weights in kilograms: the metric unit system.
    public var isMetric: Bool
    public var currency: String?
    public var country: String?
    public var language: String?
    public var version: String?
    public var externalURL: String?
    public var internalURL: String?
    /// Whether the settings were written in `configuration.yaml`, so they cannot be changed here.
    public var isConfiguredInYAML: Bool
    public var components: Set<String>

    public init(
        locationName: String? = nil,
        latitude: Double? = nil,
        longitude: Double? = nil,
        elevation: Double? = nil,
        timeZone: String? = nil,
        isMetric: Bool = true,
        currency: String? = nil,
        country: String? = nil,
        language: String? = nil,
        version: String? = nil,
        externalURL: String? = nil,
        internalURL: String? = nil,
        isConfiguredInYAML: Bool = false,
        components: Set<String> = []
    ) {
        self.locationName = locationName
        self.latitude = latitude
        self.longitude = longitude
        self.elevation = elevation
        self.timeZone = timeZone
        self.isMetric = isMetric
        self.currency = currency
        self.country = country
        self.language = language
        self.version = version
        self.externalURL = externalURL
        self.internalURL = internalURL
        self.isConfiguredInYAML = isConfiguredInYAML
        self.components = components
    }

    /// The configuration in a `get_config` answer.
    public init(value: HADashboardValue) {
        self.init(
            locationName: value["location_name"]?.stringValue,
            latitude: value["latitude"]?.doubleValue,
            longitude: value["longitude"]?.doubleValue,
            elevation: value["elevation"]?.doubleValue,
            timeZone: value["time_zone"]?.stringValue,
            // `ha-config-section-general`: metric is what reads temperatures in Celsius.
            isMetric: value["unit_system"]?["temperature"]?.stringValue != "°F",
            currency: value["currency"]?.stringValue,
            country: value["country"]?.stringValue,
            language: value["language"]?.stringValue,
            version: value["version"]?.stringValue,
            externalURL: value["external_url"]?.stringValue,
            internalURL: value["internal_url"]?.stringValue,
            isConfiguredInYAML: value["config_source"]?.stringValue == "yaml",
            components: Set(value["components"]?.stringArrayValue ?? [])
        )
    }
}
