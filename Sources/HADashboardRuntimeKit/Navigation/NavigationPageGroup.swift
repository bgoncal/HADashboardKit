import Foundation

/// The headings the frontend's navigation picker lists the pages under, in its order
/// (`ha-navigation-picker`).
public enum NavigationPageGroup: String, CaseIterable, Sendable {
    case dashboards
    case views
    case apps
    case otherRoutes = "other_routes"
}
