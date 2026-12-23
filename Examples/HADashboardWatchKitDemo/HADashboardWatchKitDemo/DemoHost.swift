import Combine
import HADashboardWatchKit

/// What the demo does with what a dashboard asks of its host: it opens the living room, and says what
/// anything else would have done, since there is no server to do it.
@MainActor
final class DemoHost: ObservableObject {
    @Published var path: [String] = []
    /// What the last request would have done with a server.
    @Published var message: String?

    let context = WatchDashboardPreviewFixtures.context

    init() {
        context.perform = { [weak self] in self?.handle($0) }
    }

    private func handle(_ request: DashboardActionRequest) {
        switch request {
        case let .navigate(page, _):
            path.append(page)
        case let .moreInfo(entityId):
            message = "Would show \(context.entityName(entityId))"
        case let .toggle(entityId):
            message = "Would toggle \(context.entityName(entityId))"
        case let .performAction(call):
            message = "Would call \(call.domain).\(call.service)"
        case let .confirm(confirmation):
            message = context.confirmationText(for: confirmation)
        default:
            message = "Not available on a watch"
        }
    }
}
