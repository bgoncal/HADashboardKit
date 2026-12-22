import Foundation
import HADashboardUIKit

/// What the preview host answers the Radio frequency panel with: canned answers, for previews, tests and
/// the demo.
@MainActor
public final class DashboardRadioFrequencyPreviewServer {
    public init() {}

    /// The answer to a request, as a server would give it.
    public func answer(_ request: RadioFrequencyServerRequest) -> Result<HADashboardValue, DashboardPanelError> {
        .failure(DashboardPanelError(message: nil))
    }
}
