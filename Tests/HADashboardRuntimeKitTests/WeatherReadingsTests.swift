import Foundation
@testable import HADashboardRuntimeKit
import HAKit
import Testing

/// The readings beside a weather entity's temperature, against the frontend's `data/weather.ts`.
struct WeatherReadingsTests {
    private let presenter = DashboardEntityPresenter(
        hass: HomeAssistantSnapshot(),
        strings: DashboardStrings(),
        describer: DashboardEntityDescriber()
    )

    /// 2026-12-17 09:00 UTC.
    private static let now = Date(timeIntervalSince1970: 1_797_498_000)

    private static var utc: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC") ?? .gmt
        return calendar
    }

    private func entity(_ attributes: [String: Any]) throws -> HAEntity {
        try #require(Fixtures.entity("weather.home", "sunny", attributes))
    }

    private func text(_ attribute: WeatherAttribute, _ value: Double, of entity: HAEntity) -> String {
        presenter.attributeText(attribute.rawValue, of: entity, value: value)
    }

    private func summary(
        of entity: HAEntity,
        steps: [WeatherPresentation.Step],
        rounds: Bool = false
    ) -> WeatherReadings.Reading? {
        WeatherReadings(entity: entity, presenter: presenter)
            .summary(of: steps, now: Self.now, calendar: Self.utc, roundsTemperature: rounds)
    }

    @Test func todaysHighAndLowComeFirst() throws {
        let entity = try entity(["humidity": 40, "temperature_unit": "°C"])
        let steps = [WeatherPresentation.Step(date: Self.now, temperature: 19.4, low: 8.6)]
        let exact = summary(of: entity, steps: steps)
        #expect(exact?.icon == nil)
        #expect(exact?.text == [19.4, 8.6].map { text(.temperature, $0, of: entity) }.joined(separator: " / "))
        #expect(summary(of: entity, steps: steps, rounds: true)?.text == [19, 9]
            .map { text(.temperature, $0, of: entity) }.joined(separator: " / "))
    }

    @Test func thenTheRainToComeAndThenTheHumidity() throws {
        let entity = try entity(["humidity": 40, "precipitation_unit": "mm"])
        let tomorrow = try #require(WeatherPresentation.Step(HADashboardValue(any: [
            "datetime": "2026-12-18T12:00:00+00:00", "temperature": 3, "precipitation": 1.26,
        ] as [String: Any])))
        #expect(summary(of: entity, steps: [tomorrow]) == .init(
            icon: .weatherRainyIcon, text: text(.precipitation, 1.3, of: entity)
        ))
        #expect(summary(of: entity, steps: []) == .init(
            icon: .waterPercentIcon, text: text(.humidity, 40, of: entity)
        ))
        #expect(summary(of: try self.entity([:]), steps: []) == nil)
    }

    @Test func aReadingTheCardNamesIsBehindItsIconOrItsName() throws {
        let entity = try entity(["dew_point": 4.6, "pressure": 1013.4, "aqi": 12])
        let readings = WeatherReadings(entity: entity, presenter: presenter)
        #expect(readings.reading(ofAttribute: "dew_point", roundsTemperature: true) == .init(
            icon: .thermometerWaterIcon, text: text(.dewPoint, 5, of: entity)
        ))
        // Only temperatures are rounded.
        #expect(readings.reading(ofAttribute: "pressure", roundsTemperature: true) == .init(
            icon: .gaugeIcon, text: presenter.attributeText("pressure", of: entity)
        ))
        let unknown = readings.reading(ofAttribute: "aqi")
        #expect(unknown.icon == nil)
        #expect(unknown.text == "\(presenter.attributeName("aqi", of: entity)) 12")
    }

    @Test func theWindSaysWhereItComesFrom() throws {
        let wind: ([String: Any]) throws -> String = { attributes in
            WeatherReadings(entity: try self.entity(attributes), presenter: self.presenter).wind
        }
        let speed = text(.windSpeed, 12, of: try entity(["wind_speed": 12]))
        #expect(try wind(["wind_speed": 12]) == speed)
        #expect(try wind(["wind_speed": 12, "wind_bearing": 45]) == "\(speed) (NE)")
        #expect(try wind(["wind_speed": 12, "wind_bearing": "45"]) == "\(speed) (NE)")
        #expect(try wind(["wind_speed": 12, "wind_bearing": "variable"]) == "\(speed) (variable)")
        #expect(try wind([:]) == "-")
        let readings = WeatherReadings(entity: try entity(["wind_speed": 12]), presenter: presenter)
        #expect(readings.reading(ofAttribute: "wind_speed") == .init(icon: .weatherWindyIcon, text: speed))
    }

    @Test func theTemperatureIsInTheEntitysUnit() throws {
        let readings = WeatherReadings(
            entity: try entity(["temperature": 18.6, "temperature_unit": "°F"]), presenter: presenter
        )
        #expect(readings.temperature() == presenter.number(18.6))
        #expect(readings.temperature(rounded: true) == "19")
        #expect(readings.temperatureUnit == "°F")
        let bare = WeatherReadings(entity: try entity([:]), presenter: presenter)
        #expect(bare.temperature() == nil)
        #expect(bare.temperatureUnit == presenter.temperatureUnit)
    }

    @Test func theAttributesWithAnIconAreTheFrontends() {
        #expect(WeatherAttribute.allCases.map(\.rawValue) == [
            "temperature", "apparent_temperature", "dew_point", "humidity", "precipitation", "cloud_coverage",
            "pressure", "visibility", "uv_index", "wind_bearing", "wind_gust_speed", "wind_speed",
        ])
        #expect(WeatherAttribute.allCases.filter(\.isTemperature) == [.temperature, .apparentTemperature, .dewPoint])
        #expect(WeatherAttribute.uvIndex.icon == .sunWirelessIcon)
        #expect(WeatherAttribute.cloudCoverage.icon == .weatherCloudyIcon)
        #expect(WeatherAttribute.visibility.icon == .weatherFogIcon)
    }
}
