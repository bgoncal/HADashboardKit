import HADashboardUIKit
import ObjectiveC
import SwiftUI

/// The preview host answers the integrations' panels from a canned server of its own
/// (``DashboardIntegrationsPreviewServer``), made the first time it is asked for.
extension DashboardPanelsPreviewHost: DashboardIntegrationsHost {
    private static var integrationsServerKey: UInt8 = 0

    /// What the integrations' panels read and change on this host.
    public var integrationsServer: DashboardIntegrationsPreviewServer {
        if let server = objc_getAssociatedObject(self, &Self.integrationsServerKey)
            as? DashboardIntegrationsPreviewServer {
            return server
        }
        let server = DashboardIntegrationsPreviewServer()
        objc_setAssociatedObject(self, &Self.integrationsServerKey, server, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        return server
    }

    public func integrations(_ request: IntegrationsServerRequest) async
        -> Result<HADashboardValue, DashboardPanelError> {
        integrationsServer.answer(request)
    }

    public func integrationsEvents(_ subscription: IntegrationsServerSubscription) -> AsyncStream<HADashboardValue> {
        integrationsServer.events(subscription)
    }
}
