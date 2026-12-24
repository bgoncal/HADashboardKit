import Combine
import HADashboardTVKit

/// What the demo does with what a dashboard asks of its host: it opens an entity's details, and says
/// what anything else would have done, since there is no server to do it.
@MainActor
final class DemoHost: ObservableObject {
    @Published var details: DashboardEntityObservable?
    /// What the last request would have done with a server.
    @Published var message: String?

    let context = DemoPage.current.context
    let view = DemoPage.current.view

    init() {
        context.perform = { [weak self] in self?.handle($0) }
        context.loadImageData = { DemoPicture.data(for: $0) }
        context.todoItems = { _ in Self.stream(DemoLists.todoItems()) }
        context.timerListTimers = { _ in Self.stream(DemoLists.timers()) }
        context.calendarEvents = { entityId, _, _ in Self.stream(DemoLists.events(of: entityId)) }
        context.loadStateHistory = { DemoRecorder.history(of: $0, hours: $1) }
        context.loadStatisticsDuringPeriod = {
            DemoPage.current == .energy ? DemoEnergy.statistics($0) : DemoRecorder.statistics($0)
        }
        context.loadStatisticsMetadata = { DemoEnergy.metadata($0) }
        context.loadStatisticDuringPeriod = { _ in ["mean": 15.64, "change": 214.2] }
    }

    private static func stream(_ values: [HADashboardValue]) -> AsyncStream<[HADashboardValue]> {
        AsyncStream { $0.yield(values) }
    }

    private func handle(_ request: DashboardActionRequest) {
        switch request {
        case let .moreInfo(entityId):
            details = context.states.observable(for: entityId)
        case let .toggle(entityId):
            message = "Would toggle \(context.entityName(entityId))"
        case let .performAction(call):
            message = "Would call \(call.domain).\(call.service)"
        case let .navigate(path, _), let .openURL(path):
            message = "Would open \(path)"
        case let .confirm(confirmation):
            message = context.confirmationText(for: confirmation)
        default:
            message = "Not available on a television"
        }
    }
}
