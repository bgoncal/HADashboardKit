/// A reading of a weather entity the frontend draws an icon for: its `weatherAttrIcons`.
public enum WeatherAttribute: String, CaseIterable {
    case temperature
    case apparentTemperature = "apparent_temperature"
    case dewPoint = "dew_point"
    case humidity
    case precipitation
    case cloudCoverage = "cloud_coverage"
    case pressure
    case visibility
    case uvIndex = "uv_index"
    case windBearing = "wind_bearing"
    case windGustSpeed = "wind_gust_speed"
    case windSpeed = "wind_speed"

    public var icon: MaterialDesignIcons {
        switch self {
        case .temperature, .apparentTemperature: .thermometerIcon
        case .dewPoint: .thermometerWaterIcon
        case .humidity: .waterPercentIcon
        case .precipitation: .weatherRainyIcon
        case .cloudCoverage: .weatherCloudyIcon
        case .pressure: .gaugeIcon
        case .visibility: .weatherFogIcon
        case .uvIndex: .sunWirelessIcon
        case .windBearing, .windGustSpeed, .windSpeed: .weatherWindyIcon
        }
    }

    /// Whether a card asked to round temperatures rounds this one: `WEATHER_TEMPERATURE_ATTRIBUTES`.
    public var isTemperature: Bool {
        switch self {
        case .temperature, .apparentTemperature, .dewPoint: true
        default: false
        }
    }
}
