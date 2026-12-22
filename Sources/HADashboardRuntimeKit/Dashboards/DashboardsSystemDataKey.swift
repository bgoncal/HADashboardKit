import Foundation

/// The keys the frontend keeps for everyone under (`FrontendSystemData`) that the dashboards'
/// pages read and save.
public enum DashboardsSystemDataKey: String, CaseIterable, Sendable {
    /// The dashboard everyone opens on (`default_panel`), with what onboarding left.
    case core
    /// The cards hidden from the energy dashboard.
    case energy
}
