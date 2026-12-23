@testable import HADashboardRuntimeKit
import Testing

/// What a section can be filled with.
@MainActor
struct DashboardEntityTypeOptionsTests {
    private let context = ServerFixtures.context()

    init() {
        DashboardGenerator().regenerate(context: context, data: ServerFixtures.data, fallbackLanguage: "en")
    }

    @Test func theDomainsInUseAreOfferedWithTheirDeviceClassesUnderThem() throws {
        let options = DashboardEntityTypeOptions(context: context)
        let domains = Set(options.types.filter { $0.deviceClass == nil }.map(\.domain))
        #expect(domains.contains("light"))
        let sensor = try #require(options.types.firstIndex(of: DashboardEntityType(domain: "sensor")))
        let classes = options.types.filter { $0.domain == "sensor" && $0.deviceClass != nil }
        #expect(!classes.isEmpty)
        #expect(Array(options.types[(sensor + 1)...].prefix(classes.count)) == classes)
        #expect(!options.types.contains { $0.domain == "light" && $0.deviceClass != nil })
    }

    @Test func aDomainStandsForItsDeviceClasses() {
        let options = DashboardEntityTypeOptions(context: context)
        let sensor = DashboardEntityType(domain: "sensor")
        #expect(!options.offered(beside: [sensor]).contains { $0.domain == "sensor" })
        let battery = DashboardEntityType(domain: "sensor", deviceClass: "battery")
        #expect(options.offered(beside: [battery]).contains(sensor))
        #expect(!options.offered(beside: [battery]).contains(battery))
        let light = DashboardEntityType(domain: "light")
        #expect(DashboardEntityTypeOptions.reduced([battery, light, sensor]) == [light, sensor])
        #expect(DashboardEntityTypeOptions.reduced([battery, light]) == [battery, light])
    }
}
