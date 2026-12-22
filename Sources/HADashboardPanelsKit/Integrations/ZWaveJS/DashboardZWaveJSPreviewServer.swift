import Foundation
import HADashboardUIKit

/// What the preview host answers the Z-Wave panel with: canned answers, for previews, tests and
/// the demo.
@MainActor
public final class DashboardZWaveJSPreviewServer {
    public init() {}

    /// The answer to a request, as a server would give it.
    public func answer(_ request: ZWaveJSServerRequest) -> Result<HADashboardValue, DashboardPanelError> {
        .failure(DashboardPanelError(message: nil))
    }

    /// What the server sends to a subscription, then nothing more.
    public func events(_ subscription: ZWaveJSServerSubscription) -> AsyncStream<HADashboardValue> {
        AsyncStream { $0.finish() }
    }
}
