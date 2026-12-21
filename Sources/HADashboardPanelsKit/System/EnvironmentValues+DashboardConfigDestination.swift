import SwiftUI

private struct DashboardConfigDestinationKey: EnvironmentKey {
    static let defaultValue = DashboardConfigDestination.none
}

public extension EnvironmentValues {
    /// Where the settings' rows lead, which the host sets.
    var dashboardConfigDestination: DashboardConfigDestination {
        get { self[DashboardConfigDestinationKey.self] }
        set { self[DashboardConfigDestinationKey.self] = newValue }
    }
}
