import Foundation
import HAKit

/// The short readings a weather entity's card and details put beside its temperature, in words.
public struct WeatherReadings {
    /// A reading, with the icon or the name that says what it is.
    public struct Reading: Equatable {
        public let icon: MaterialDesignIcons?
        public let text: String
    }

    private let entity: HAEntity
    private let presenter: DashboardEntityPresenter
    private let attributes: DashboardEntityAttributes

    public init(entity: HAEntity, presenter: DashboardEntityPresenter) {
        self.entity = entity
        self.presenter = presenter
        self.attributes = DashboardEntityAttributes(entity)
    }

    /// Today's high and low, or how much it will rain, or the humidity:
    /// `getSecondaryWeatherAttribute`.
    public func summary(
        of steps: [WeatherPresentation.Step],
        now: Date,
        calendar: Calendar,
        roundsTemperature: Bool = false
    ) -> Reading? {
        if let extrema = WeatherPresentation.extrema(of: steps, now: now, calendar: calendar) {
            let text = [extrema.high, extrema.low].compactMap { $0 }
                .map { self.text(.temperature, roundsTemperature ? $0.rounded() : $0) }
                .joined(separator: " / ")
            return Reading(icon: nil, text: text)
        }
        if let precipitation = steps.first?.precipitation {
            return reading(.precipitation, precipitation)
        }
        return attributes.number(WeatherAttribute.humidity.rawValue).map { reading(.humidity, $0) }
    }

    /// The reading a card names with `secondary_info_attribute`, behind its icon, or behind its
    /// name when it has none.
    public func reading(ofAttribute name: String, roundsTemperature: Bool = false) -> Reading {
        guard let attribute = WeatherAttribute(rawValue: name) else {
            let label = presenter.strings.frontendString("ui.card.weather.attributes.\(name)")
                ?? presenter.attributeName(name, of: entity)
            return Reading(icon: nil, text: "\(label) \(presenter.attributeText(name, of: entity))")
        }
        if attribute == .windSpeed {
            return Reading(icon: attribute.icon, text: wind)
        }
        let rounded = roundsTemperature && attribute.isTemperature ? attributes.number(name)?.rounded() : nil
        return Reading(icon: attribute.icon, text: presenter.attributeText(name, of: entity, value: rounded))
    }

    /// The wind's speed, and where it comes from when the entity says: `getWind`.
    public var wind: String {
        let speed = attributes.number(WeatherAttribute.windSpeed.rawValue).map { text(.windSpeed, $0) } ?? "-"
        let bearing = WeatherAttribute.windBearing.rawValue
        let degrees = attributes.number(bearing) ?? attributes.string(bearing).flatMap(Double.init)
        if let direction = degrees.flatMap(CardinalDirection.init(bearing:)) {
            return "\(speed) (\(presenter.strings.weatherCardinalDirection(direction)))"
        }
        // A bearing that is already words is written as it is.
        return attributes.string(bearing).map { "\(speed) (\($0))" } ?? speed
    }

    /// The temperature now, in figures.
    public func temperature(rounded: Bool = false) -> String? {
        attributes.number(WeatherAttribute.temperature.rawValue).map {
            rounded ? presenter.format($0, fractionDigits: 0) : presenter.number($0)
        }
    }

    public var temperatureUnit: String {
        attributes.string("temperature_unit") ?? presenter.temperatureUnit
    }

    private func reading(_ attribute: WeatherAttribute, _ value: Double) -> Reading {
        Reading(icon: attribute.icon, text: text(attribute, (value * 10).rounded() / 10))
    }

    private func text(_ attribute: WeatherAttribute, _ value: Double) -> String {
        presenter.attributeText(attribute.rawValue, of: entity, value: value)
    }
}
