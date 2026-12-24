import Foundation
import HADashboardTVKit

/// Which dashboard the demo shows: the one named by its launch argument (`-page pictures`).
enum DemoPage: String {
    case home
    case pictures
    case graphs
    case lists
    case energy

    static var current: DemoPage {
        UserDefaults.standard.string(forKey: "page").flatMap(DemoPage.init) ?? .home
    }

    /// `-light YES` for the light theme.
    static let theme: ResolvedTheme = UserDefaults.standard.bool(forKey: "light") ? .light : .dark

    @MainActor
    var view: HADashboardView {
        switch self {
        case .home: TVDashboardPreviewFixtures.view
        case .pictures: TVDashboardPreviewFixtures.picturesView
        case .graphs: TVDashboardPreviewFixtures.graphsView
        case .lists: TVDashboardPreviewFixtures.listsView
        case .energy: TVEnergyPreviewFixtures.view
        }
    }

    @MainActor
    var context: DashboardContext {
        self == .energy ? TVEnergyPreviewFixtures.context : TVDashboardPreviewFixtures.context
    }
}
