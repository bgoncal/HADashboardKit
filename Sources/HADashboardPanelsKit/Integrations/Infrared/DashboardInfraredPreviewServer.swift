import Foundation
import HADashboardUIKit

/// What the preview host answers the Infrared panel with: canned answers, for previews, tests and
/// the demo.
@MainActor
public final class DashboardInfraredPreviewServer {
    public init() {}

    /// The answer to a request, as a server would give it.
    public func answer(_ request: InfraredServerRequest) -> Result<HADashboardValue, DashboardPanelError> {
        .failure(DashboardPanelError(message: nil))
    }
}
