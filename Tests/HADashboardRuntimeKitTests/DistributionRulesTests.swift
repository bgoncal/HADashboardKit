import Foundation
@testable import HADashboardRuntimeKit
import HAKit
import Testing

/// The distribution card's rules, against the frontend's `hui-distribution-card`.
struct DistributionRulesTests {
    private func entity(_ entityId: String, _ state: String, _ attributes: [String: Any] = [:]) -> HAEntity? {
        try? HAEntity(
            entityId: entityId,
            state: state,
            lastChanged: Date(),
            lastUpdated: Date(),
            attributes: attributes,
            context: .init(id: entityId, userId: nil, parentId: nil)
        )
    }

    @Test func entitiesOfSeveralDomainsOrDeviceClassesCannotShareABar() {
        let entities = [
            entity("sensor.washer", "400", ["device_class": "power"]),
            entity("sensor.dryer", "250", ["device_class": "power"]),
            entity("sensor.temperature", "21", ["device_class": "temperature"]),
            entity("number.limit", "10"),
        ].compactMap { $0 }
        func find(_ entityId: String) -> HAEntity? {
            entities.first { $0.entityId == entityId }
        }
        #expect(DistributionRules.mismatch(of: ["sensor.washer", "sensor.dryer", "sensor.gone"], entity: find) == nil)
        #expect(
            DistributionRules.mismatch(of: ["sensor.washer", "sensor.temperature"], entity: find)
                == .deviceClasses(["power", "temperature"])
        )
        #expect(
            DistributionRules.mismatch(of: ["sensor.washer", "number.limit"], entity: find)
                == .domains(["sensor", "number"])
        )
    }

    @Test func aReadingIsCountedWithoutTheUnitsPrefix() throws {
        let kilowatts = try #require(entity("sensor.heat_pump", "1.5", ["unit_of_measurement": "kW"]))
        #expect(DistributionRules.value(of: kilowatts) == 1500)
        let metres = try #require(entity("sensor.depth", "2", ["unit_of_measurement": "m"]))
        #expect(DistributionRules.value(of: metres) == 2)
        #expect(DistributionRules.normalized(250, unit: "mW") == 0.25)
        let off = try #require(entity("sensor.idle", "0", ["unit_of_measurement": "W"]))
        #expect(DistributionRules.value(of: off) == nil)
        let unknown = try #require(entity("sensor.gone", "unavailable"))
        #expect(DistributionRules.value(of: unknown) == nil)
    }
}
