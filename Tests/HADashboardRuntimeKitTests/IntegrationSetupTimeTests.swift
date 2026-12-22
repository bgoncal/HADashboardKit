import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// The integrations whose setup took the longest, as the startup details list them from the
/// server's `integration/setup_info`.
struct IntegrationSetupTimeTests {
    @Test func theSlowestComeFirstAndThoseWithoutATimeAreLeftOut() {
        let slowest = IntegrationSetupTime.slowest(from: [
            ["domain": "met", "seconds": 1.86],
            ["domain": "automation"],
            ["domain": "esphome", "seconds": 28.94],
            ["domain": "hue", "seconds": 4.52],
            ["seconds": 99],
            ["domain": "script", "seconds": .null],
        ])

        #expect(slowest == [
            IntegrationSetupTime(domain: "esphome", seconds: 28.94),
            IntegrationSetupTime(domain: "hue", seconds: 4.52),
            IntegrationSetupTime(domain: "met", seconds: 1.86),
        ])
    }

    @Test func noMoreThanTenAreListed() {
        let setups = (1 ... 14).map { index -> HADashboardValue in
            ["domain": .string("integration_\(index)"), "seconds": .number(Double(index))]
        }

        let slowest = IntegrationSetupTime.slowest(from: .array(setups))

        #expect(IntegrationSetupTime.slowestLimit == 10)
        #expect(slowest.map(\.seconds) == [14, 13, 12, 11, 10, 9, 8, 7, 6, 5])
        #expect(IntegrationSetupTime.slowest(from: .array(setups), limit: 2).map(\.domain) == [
            "integration_14", "integration_13",
        ])
    }

    @Test func anAnswerThatIsNotAListHasNone() {
        #expect(IntegrationSetupTime.slowest(from: .null).isEmpty)
        #expect(IntegrationSetupTime.slowest(from: [:]).isEmpty)
    }

    @Test func anIntegrationIsToldApartByItsDomain() {
        #expect(IntegrationSetupTime(domain: "hue", seconds: 1).id == "hue")
    }
}
