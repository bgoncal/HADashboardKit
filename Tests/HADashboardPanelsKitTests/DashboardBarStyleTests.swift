@testable import HADashboardPanelsKit
import SwiftUI
import Testing

/// A screen of the native home shows the host's line under its title, and nothing where the host
/// has none.
struct DashboardBarStyleTests {
    @Test func theHostHasNoLineUnlessItSaysSo() {
        #expect(EnvironmentValues().dashboardBarSubtitle == nil)
        #expect(DashboardBarStyle.subtitleText(nil).isEmpty)
    }

    @Test func theHostsLineIsWhatTheBarShows() {
        var environment = EnvironmentValues()
        environment.dashboardBarSubtitle = "Not connected"
        #expect(environment.dashboardBarSubtitle == "Not connected")
        #expect(DashboardBarStyle.subtitleText(environment.dashboardBarSubtitle) == "Not connected")
    }
}
