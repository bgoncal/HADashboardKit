import Foundation
import HADashboardTVKit

/// Which dashboard the demo shows: the one named by its launch argument (`-page pictures`).
enum DemoPage: String {
    case home
    case pictures
    case graphs
    case lists

    static var current: DemoPage {
        UserDefaults.standard.string(forKey: "page").flatMap(DemoPage.init) ?? .home
    }

    @MainActor
    var view: HADashboardView {
        switch self {
        case .home: TVDashboardPreviewFixtures.view
        case .pictures: TVDashboardPreviewFixtures.picturesView
        case .graphs: TVDashboardPreviewFixtures.graphsView
        case .lists: TVDashboardPreviewFixtures.listsView
        }
    }
}
