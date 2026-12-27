@testable import HADashboardKit
@testable import HADashboardRuntimeKit
import HAKit
import Testing

/// What a gauge card's dial shows, against the frontend's `hui-gauge-card`.
struct GaugeReadingTests {
    private let presenter = DashboardEntityPresenter(
        hass: HomeAssistantSnapshot(),
        strings: DashboardStrings(),
        describer: DashboardEntityDescriber()
    )

    private func reading(
        _ options: [String: HADashboardValue] = [:],
        state: String = "42",
        attributes: [String: Any] = [:]
    ) throws -> GaugeReading? {
        let config = HADashboardValue.object(["entity": "sensor.power"].merging(options) { $1 })
        let card = try #require(HADashboardGaugeCard(value: config))
        let entity = try #require(Fixtures.entity("sensor.power", state, attributes))
        return GaugeReading(card: card, entity: entity, presenter: presenter)
    }

    private static let segments: HADashboardValue = [
        ["from": 50, "color": "red", "label": "High"], ["from": 0, "color": "green"],
    ]

    @Test(arguments: ["unavailable", "unknown", "nan", "inf", "on"])
    func anEntityWithNoNumberHasNoDial(state: String) throws {
        #expect(try reading(state: state) == nil)
    }

    @Test func anAttributeCanStandInForTheState() throws {
        #expect(try reading(["attribute": "load"], state: "on", attributes: ["load": 12])?.value == 12)
        #expect(try reading(["attribute": "load"]) == nil)
    }

    @Test func aDialWithoutANeedleHasTheColourOfTheBandItReached() throws {
        #expect(try reading(["segments": Self.segments])?.colorName == "green")
        let high = try #require(try reading(["segments": Self.segments], state: "50"))
        #expect(high.colorName == "red")
        #expect(high.levels.isEmpty)
        // Only a needle's band is called by its label.
        #expect(high.text != "High")
        #expect(try reading(["segments": Self.segments], state: "-1")?.colorName == nil)
        #expect(try reading(["color": "teal"])?.colorName == "teal")
    }

    @Test func aNeedleMovesOverEveryBandInOrder() throws {
        let high = try #require(try reading(["needle": true, "segments": Self.segments], state: "70"))
        #expect(high.levels == [.init(from: 0, colorName: "green"), .init(from: 50, colorName: "red")])
        #expect(high.colorName == nil)
        #expect(high.text == "High")
        let plain = try #require(try reading(["needle": true, "min": 10, "color": "teal"]))
        #expect(plain.levels == [.init(from: 10, colorName: "teal")])
    }

    @Test(arguments: [("%", "42%"), ("W", "42 W"), ("", "42")])
    func theCardsUnitIsWrittenAsTheFrontendWritesIt(unit: String, expected: String) throws {
        #expect(try reading(["unit": .string(unit)])?.text == expected)
    }

    @Test func aCardWithoutAUnitSaysWhatTheEntitySays() throws {
        let attributes = ["unit_of_measurement": "W"]
        let entity = try #require(Fixtures.entity("sensor.power", "42", attributes))
        #expect(try reading(attributes: attributes)?.text == presenter.stateText(entity))
    }
}
