import Foundation
import HAKit

/// The forecast a `weather-forecast` card shows and what kind it is: the frontend's `getForecast`
/// and the part of `hui-weather-forecast-card` that picks its entries.
public struct WeatherCardForecast {
    public let type: WeatherForecastType?
    /// Every step of the forecast, which the reading under the temperature is taken from.
    public let steps: [WeatherPresentation.Step]
    /// The steps the card has a column for.
    public let shown: [WeatherPresentation.Step]

    /// How many entries the frontend shows when the card does not say.
    static let defaultSlots = 5
    /// A forecast of no more entries than this is taken for a stub.
    static let stubLength = 2

    /// - Parameter streamed: what the server sends for the kind of forecast `requestedType` names.
    public init(card: HADashboardWeatherForecastCard, entity: HAEntity, streamed: [HADashboardValue]?) {
        var type = Self.requestedType(card: card, entity: entity)
        var entries = type == nil ? [] : streamed.flatMap { $0.count > Self.stubLength ? $0 : nil } ?? []
        if entries.isEmpty, Self.namedType(of: card) == nil {
            // An older integration keeps its forecast among the entity's attributes.
            entries = (entity.attributes.dictionary["forecast"] as? [Any])?.map { HADashboardValue(any: $0) } ?? []
            entries = entries.count > Self.stubLength ? entries : []
            type = Self.type(spacedAs: entries.compactMap(WeatherPresentation.Step.init))
        }
        let steps = entries.compactMap(WeatherPresentation.Step.init)
        self.type = type
        self.steps = steps
        self.shown = card.showsForecast ? Array(steps.prefix(card.forecastSlots ?? Self.defaultSlots)) : []
    }

    /// The kind of forecast to ask the server for: the one the card names, else the first the
    /// entity has. `nil` when there is nothing to ask for.
    public static func requestedType(
        card: HADashboardWeatherForecastCard,
        entity: HAEntity?
    ) -> WeatherForecastType? {
        guard card.forecastType != legacyType else { return nil }
        return namedType(of: card)
            ?? WeatherForecastType.supported(by: DashboardEntityAttributes(entity).supportedFeatures).first
    }

    /// What a card asks for that wants only the forecast among the entity's attributes.
    private static let legacyType = "legacy"

    /// The kind the card names, `nil` for "legacy" and for one the app does not know.
    private static func namedType(of card: HADashboardWeatherForecastCard) -> WeatherForecastType? {
        card.forecastType.flatMap(WeatherForecastType.init(rawValue:))
    }

    /// What kind a forecast that does not say is, by how far apart its entries are.
    private static func type(spacedAs steps: [WeatherPresentation.Step]) -> WeatherForecastType? {
        guard steps.count > stubLength else { return nil }
        let hours = steps[2].date.timeIntervalSince(steps[1].date) / 3600
        return hours < 8 ? .hourly : hours < 24 ? .twiceDaily : .daily
    }
}
