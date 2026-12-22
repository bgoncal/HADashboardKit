import Foundation
import HADashboardUIKit

/// What the preview host answers the Z-Wave panel with: one network of five nodes (the
/// controller, one asleep, one dead, one whose interview is not over), three provisioned devices,
/// its statistics and its log. What the pages change (the log level, the provisioned devices) is
/// kept, so the demo shows it; nothing is sent anywhere.
@MainActor
public final class DashboardZWaveJSPreviewServer {
    /// `connected` or `disconnected`, as the client's state.
    public var clientState = "connected"
    /// The controller's inclusion state, as its number.
    public var inclusionState = 0
    public private(set) var provisioningEntries = DashboardZWaveJSPreviewFixtures.provisioningEntries
    public private(set) var logLevel = "info"
    public var dataCollection: HADashboardValue = ["enabled": true, "opted_in": true]
    /// What the exclusion sends, oldest first.
    public var removeNodeMessages = DashboardZWaveJSPreviewFixtures.removeNodeMessages
    /// What the rebuilding of the routes sends, oldest first.
    public var rebuildRoutesMessages = DashboardZWaveJSPreviewFixtures.rebuildRoutesMessages

    public init() {}

    /// The answer to a request, as a server would give it.
    public func answer(_ request: ZWaveJSServerRequest) -> Result<HADashboardValue, DashboardPanelError> {
        switch request {
        case .networkStatus, .networkStatusOfDevice:
            return .success(DashboardZWaveJSPreviewFixtures.network(state: clientState, inclusionState: inclusionState))
        case .provisioningEntries:
            return .success(.array(provisioningEntries))
        case .dataCollectionStatus:
            return .success(dataCollection)
        case let .unprovisionSmartStartNode(_, dsk, nodeId):
            provisioningEntries.removeAll {
                (dsk != nil && $0["dsk"]?.stringValue == dsk) || (nodeId != nil && $0["nodeId"]?.intValue == nodeId)
            }
            return .success(.null)
        case .logConfig:
            return .success(DashboardZWaveJSPreviewFixtures.logConfig(level: logLevel))
        case let .setLogLevel(_, level):
            logLevel = level.rawValue
            return .success(.null)
        case .hardResetController:
            return .success("zwave-controller")
        case .nodeStatus:
            return .success(["node_id": 12, "ready": true, "status": 3])
        case .nodeMetadata:
            return .success([
                "node_id": 12, "exclusion": "Press the button on the device three times within 1.5 seconds.",
                "inclusion": "Press the button on the device three times within 1.5 seconds.", "manual": "",
                "wakeup": "", "reset": "", "device_database_url": "https://devices.zwave-js.io/?jumpTo=0x0086:0x0002",
            ])
        case .beginRebuildingRoutes, .stopRebuildingRoutes, .stopInclusion, .stopExclusion:
            return .success(true)
        default:
            return .failure(DashboardPanelError(message: nil))
        }
    }

    /// What the server sends to a subscription.
    public func events(_ subscription: ZWaveJSServerSubscription) -> AsyncStream<HADashboardValue> {
        switch subscription {
        case .controllerStatistics:
            return stream([DashboardZWaveJSPreviewFixtures.controllerStatistics], staysOpen: true)
        case .logUpdates:
            return stream(DashboardZWaveJSPreviewFixtures.logMessages, staysOpen: true)
        case .removeNode, .removeFailedNode:
            return stream(removeNodeMessages, staysOpen: false)
        case .rebuildRoutesProgress:
            return stream(rebuildRoutesMessages, staysOpen: true)
        default:
            return AsyncStream { $0.finish() }
        }
    }

    private func stream(_ messages: [HADashboardValue], staysOpen: Bool) -> AsyncStream<HADashboardValue> {
        AsyncStream { continuation in
            for message in messages {
                continuation.yield(message)
            }
            if !staysOpen {
                continuation.finish()
            }
        }
    }
}
