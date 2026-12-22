import Foundation
import HADashboardUIKit

/// What the preview host answers the Matter panel with: canned answers, for previews, tests and
/// the demo.
@MainActor
public final class DashboardMatterPreviewServer {
    public init() {}

    /// The answer to a request, as a server would give it.
    public func answer(_ request: MatterServerRequest) -> Result<HADashboardValue, DashboardPanelError> {
        .failure(DashboardPanelError(message: nil))
    }

    /// What the server sends to a subscription, then nothing more.
    public func events(_ subscription: MatterServerSubscription) -> AsyncStream<HADashboardValue> {
        AsyncStream { $0.finish() }
    }
}
