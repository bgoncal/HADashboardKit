import Foundation

/// The keys the frontend keeps for the user under (`FrontendUserData`) that the dashboards' pages
/// read and save.
public enum DashboardsUserDataKey: String, CaseIterable, Sendable {
    /// The dashboard the user opens on (`default_panel`).
    case core
    /// The sidebar's order and what is hidden from it.
    case sidebar
    /// The meters the user does not want suggested for the energy dashboard.
    case energy
}
