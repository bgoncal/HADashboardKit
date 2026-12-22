import Foundation
import HADashboardUIKit

/// What the preview host answers the Modbus panel with: canned answers, for previews, tests and
/// the demo.
@MainActor
public final class DashboardModbusPreviewServer {
    public init() {}

    /// The answer to a request, as a server would give it.
    public func answer(_ request: ModbusServerRequest) -> Result<HADashboardValue, DashboardPanelError> {
        .failure(DashboardPanelError(message: nil))
    }
}
