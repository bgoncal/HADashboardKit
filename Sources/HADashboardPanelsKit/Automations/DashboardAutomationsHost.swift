import HADashboardUIKit
import SwiftUI

/// What the automation, script and scene editors, the traces and the blueprints need from the app
/// that shows them, besides what every page does: the server's answers to their requests, and
/// what they follow on it.
@MainActor
public protocol DashboardAutomationsHost: DashboardPanelsHost {
    /// Reads what the editors, traces and blueprints show, or asks the server to do what they
    /// offer: over REST for a request with a ``AutomationsServerRequest/path``, over the WebSocket
    /// with its ``AutomationsServerRequest/command`` otherwise. The server's answer (`null` for a
    /// request that answers nothing), or what it said went wrong.
    func automations(_ request: AutomationsServerRequest) async -> Result<HADashboardValue, DashboardPanelError>
    /// What the server says of a subscription from now on, a message at a time. The stream ends
    /// when the server stops, and the subscription when the stream is let go of.
    func automationsUpdates(_ subscription: AutomationsServerSubscription) -> AsyncStream<HADashboardValue>
}

public extension DashboardAutomationsHost {
    /// A host that follows nothing has nothing to say.
    func automationsUpdates(_ subscription: AutomationsServerSubscription) -> AsyncStream<HADashboardValue> {
        AsyncStream { $0.finish() }
    }
}

extension DashboardAutomationsHost {
    /// Reads one of the server's answers and what it holds: `nil` when the server could not be
    /// asked.
    func automations<Value>(
        _ request: AutomationsServerRequest,
        _ read: (HADashboardValue) -> Value?
    ) async -> Value? {
        switch await automations(request) {
        case let .success(value): read(value)
        case .failure: nil
        }
    }
}
