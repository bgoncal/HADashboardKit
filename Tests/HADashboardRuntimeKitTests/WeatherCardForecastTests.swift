@testable import HADashboardKit
@testable import HADashboardRuntimeKit
import HAKit
import Testing

/// Which forecast a weather card shows, against the frontend's `getForecast`.
struct WeatherCardForecastTests {
    private func card(_ options: [String: HADashboardValue] = [:]) throws -> HADashboardWeatherForecastCard {
        let config = HADashboardValue.object(["entity": "weather.home"].merging(options) { $1 })
        return try #require(HADashboardWeatherForecastCard(value: config))
    }

    private func entity(_ attributes: [String: Any] = [:]) throws -> HAEntity {
        try #require(Fixtures.entity("weather.home", "sunny", attributes))
    }

    /// Entries a number of hours apart, as the server sends them.
    private func entries(_ count: Int, hoursApart: Int = 24) -> [[String: Any]] {
        (0 ..< count).map { index in
            let hours = index * hoursApart
            let day = String(format: "%02d", 1 + hours / 24)
            let hour = String(format: "%02d", hours % 24)
            return ["datetime": "2026-12-\(day)T\(hour):00:00+00:00", "temperature": index]
        }
    }

    private func streamed(_ count: Int) -> [HADashboardValue] {
        entries(count).map { HADashboardValue(any: $0) }
    }

    @Test func theCardsKindIsAskedForElseTheFirstTheEntityHas() throws {
        let entity = try entity(["supported_features": 2 | 4])
        let requested: (HADashboardValue?) throws -> WeatherForecastType? = { type in
            WeatherCardForecast.requestedType(
                card: try self.card(type.map { ["forecast_type": $0] } ?? [:]),
                entity: entity
            )
        }
        #expect(try requested("hourly") == .hourly)
        #expect(try requested(nil) == WeatherForecastType.supported(by: 2 | 4).first)
        #expect(try requested("legacy") == nil)
        #expect(WeatherCardForecast.requestedType(card: try card(), entity: nil) == nil)
    }

    @Test func fiveEntriesAreShownUnlessTheCardSaysHowMany() throws {
        let entity = try entity(["supported_features": 1])
        let usual = WeatherCardForecast(card: try card(), entity: entity, streamed: streamed(7))
        #expect(usual.type == .daily)
        #expect(usual.steps.count == 7)
        #expect(usual.shown.count == 5)
        let three = WeatherCardForecast(card: try card(["forecast_slots": 3]), entity: entity, streamed: streamed(7))
        #expect(three.shown.count == 3)
        let hidden = WeatherCardForecast(
            card: try card(["show_forecast": false]), entity: entity, streamed: streamed(7)
        )
        #expect(hidden.steps.count == 7)
        #expect(hidden.shown.isEmpty)
    }

    @Test(arguments: [(1, WeatherForecastType.hourly), (12, .twiceDaily), (24, .daily)])
    func anOlderForecastIsOfTheKindItsEntriesAreApart(hours: Int, expected: WeatherForecastType) throws {
        let entity = try entity(["forecast": entries(4, hoursApart: hours)])
        let forecast = WeatherCardForecast(card: try card(), entity: entity, streamed: nil)
        #expect(forecast.type == expected)
        #expect(forecast.shown.count == 4)
    }

    @Test func anOlderForecastDoesNotStandInForAKindTheCardNames() throws {
        let entity = try entity(["forecast": entries(4), "supported_features": 2])
        let named = WeatherCardForecast(card: try card(["forecast_type": "hourly"]), entity: entity, streamed: nil)
        #expect(named.steps.isEmpty)
        let legacy = WeatherCardForecast(card: try card(["forecast_type": "legacy"]), entity: entity, streamed: nil)
        #expect(legacy.steps.count == 4)
    }

    @Test func aForecastOfTwoEntriesIsAStub() throws {
        let streamedStub = WeatherCardForecast(
            card: try card(), entity: try entity(["supported_features": 1]), streamed: streamed(2)
        )
        #expect(streamedStub.steps.isEmpty)
        let older = WeatherCardForecast(card: try card(), entity: try entity(["forecast": entries(2)]), streamed: nil)
        #expect(older.steps.isEmpty)
        #expect(older.type == nil)
    }
}
