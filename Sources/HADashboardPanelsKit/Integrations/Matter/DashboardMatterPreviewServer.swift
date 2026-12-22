import Foundation
import HADashboardUIKit

/// What the preview host answers the Matter panel with: a small network, a node's diagnostics
/// with three fabrics, a ping, and a commissioning window. A fabric that is removed stays
/// removed; nothing is sent anywhere.
@MainActor
public final class DashboardMatterPreviewServer {
    public private(set) var diagnostics = DashboardMatterPreviewFixtures.diagnostics
    /// What a ping answers; an empty object draws "no address found".
    public var ping = DashboardMatterPreviewFixtures.ping
    /// What the requests that do something say went wrong; `nil` for a server that does them.
    public var failure: DashboardPanelError?

    public init() {}

    /// The answer to a request, as a server would give it.
    public func answer(_ request: MatterServerRequest) -> Result<HADashboardValue, DashboardPanelError> {
        switch request {
        case .networkTopology:
            return .success(DashboardMatterPreviewFixtures.topology)
        case .nodeDiagnostics:
            return .success(diagnostics)
        default:
            break
        }
        if let failure {
            return .failure(failure)
        }
        switch request {
        case .pingNode:
            return .success(ping)
        case .openCommissioningWindow:
            return .success(DashboardMatterPreviewFixtures.commissioning)
        case let .removeFabric(_, fabricIndex):
            let fabrics = (diagnostics["active_fabrics"]?.arrayValue ?? []).filter { $0["fabric_index"]?.intValue != fabricIndex }
            diagnostics = diagnostics.merging(["active_fabrics": .array(fabrics)])
            return .success(.null)
        default:
            return .success(.null)
        }
    }

    /// What the server sends to a subscription.
    public func events(_ subscription: MatterServerSubscription) -> AsyncStream<HADashboardValue> {
        AsyncStream { continuation in
            continuation.yield(DashboardMatterPreviewFixtures.topology)
        }
    }
}
