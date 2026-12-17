import Foundation

/// The `weather-forecast` card: the weather now, over the forecast. `WeatherForecastCardConfig` in
/// the frontend.
public struct HADashboardWeatherForecastCard: Equatable, Sendable {
    public let entity: String
    public let name: HADashboardEntityContent?
    public let showsCurrent: Bool
    public let showsForecast: Bool
    /// `daily`, `hourly` or `twice_daily`; `nil` leaves the choice to what the entity offers.
    public let forecastType: String?
    public let forecastSlots: Int?
    /// The attribute shown next to the temperature, in place of the forecast's extremes.
    public let secondaryInfoAttribute: String?
    public let roundsTemperature: Bool
    public let tapAction: HADashboardAction?
    /// The theme the card is drawn in, in place of the dashboard's.
    public let theme: String?
    public let holdAction: HADashboardAction?
    public let doubleTapAction: HADashboardAction?

    public init?(value: HADashboardValue) {
        guard let entity = value["entity"]?.stringValue else {
            return nil
        }
        self.entity = entity
        self.name = HADashboardEntityContent(name: value["name"])
        self.showsCurrent = value["show_current"]?.boolValue ?? true
        self.showsForecast = value["show_forecast"]?.boolValue ?? true
        self.forecastType = value["forecast_type"]?.stringValue
        self.forecastSlots = value["forecast_slots"]?.intValue
        self.secondaryInfoAttribute = value["secondary_info_attribute"]?.stringValue
        self.roundsTemperature = value["round_temperature"]?.boolValue ?? false
        self.tapAction = HADashboardAction(value: value["tap_action"])
        self.theme = value["theme"]?.stringValue
        self.holdAction = HADashboardAction(value: value["hold_action"])
        self.doubleTapAction = HADashboardAction(value: value["double_tap_action"])
    }
}
