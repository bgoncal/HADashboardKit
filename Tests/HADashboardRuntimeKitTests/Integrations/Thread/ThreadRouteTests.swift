import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// The addresses of `thread-config-dashboard-router`.
struct ThreadRouteTests {
    @Test func theDashboardIsReadWithItsConfigEntry() {
        #expect(ThreadRoute(address: "/config/thread") == .dashboard(configEntryId: nil))
        #expect(ThreadRoute(address: "/config/thread/dashboard") == .dashboard(configEntryId: nil))
        #expect(ThreadRoute(address: "/config/thread?config_entry=01THREAD") == .dashboard(configEntryId: "01THREAD"))
        #expect(ThreadRoute(address: "/config/thread/dashboard?config_entry=01THREAD")
            == .dashboard(configEntryId: "01THREAD"))
        #expect(ThreadRoute(address: "/config/thread/dashboard?config_entry=") == .dashboard(configEntryId: nil))
    }

    @Test func aNetworksInformationIsReadByItsDataset() {
        #expect(ThreadRoute(address: "/config/thread/network-info/01JDATASET")
            == .networkInfo(datasetId: "01JDATASET", configEntryId: nil))
        #expect(ThreadRoute(address: "/config/thread/network-info/01JDATASET?config_entry=01THREAD")
            == .networkInfo(datasetId: "01JDATASET", configEntryId: "01THREAD"))
    }

    @Test func otherAddressesAreNot() {
        #expect(ThreadRoute(address: "/config/thread/network-info") == nil)
        #expect(ThreadRoute(address: "/config/thread/network-info/a/b") == nil)
        #expect(ThreadRoute(address: "/config/thread/made-up") == nil)
        #expect(ThreadRoute(address: "/config/matter") == nil)
    }

    @Test func aRouteIsWrittenBackAsItsAddress() {
        #expect(ThreadRoute.dashboard(configEntryId: nil).address == "/config/thread/dashboard")
        #expect(ThreadRoute.dashboard(configEntryId: "01T").address == "/config/thread/dashboard?config_entry=01T")
        #expect(ThreadRoute.networkInfo(datasetId: "01D", configEntryId: nil).address
            == "/config/thread/network-info/01D")
        #expect(ThreadRoute.networkInfo(datasetId: "01D", configEntryId: "01T").address
            == "/config/thread/network-info/01D?config_entry=01T")
        for route in [
            ThreadRoute.dashboard(configEntryId: nil), .dashboard(configEntryId: "01T"),
            .networkInfo(datasetId: "01D", configEntryId: nil), .networkInfo(datasetId: "01D", configEntryId: "01T"),
        ] {
            #expect(ThreadRoute(address: route.address) == route)
            #expect(IntegrationsRoute(address: route.address) == .thread(route))
        }
    }
}
