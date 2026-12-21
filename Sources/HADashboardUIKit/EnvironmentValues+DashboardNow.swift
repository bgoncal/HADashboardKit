import SwiftUI

private struct DashboardNowKey: EnvironmentKey {
    static let defaultValue: Date? = nil
}

extension EnvironmentValues {
    /// What the cards that show a day count as now, in place of the clock's: for the tests and the
    /// previews, which draw the same days every time. `nil` follows the clock.
    var dashboardNow: Date? {
        get { self[DashboardNowKey.self] }
        set { self[DashboardNowKey.self] = newValue }
    }
}
