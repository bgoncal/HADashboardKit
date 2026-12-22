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
    /// What an inclusion sends, oldest first; it then stays open, as an inclusion under way.
    public var addNodeMessages = DashboardZWaveJSPreviewFixtures.addNodeMessages
    /// Whether the controller supports SmartStart, which offers the ways to add a device.
    public var supportsSmartStart = true
    /// What the rebuilding of the routes sends, oldest first.
    public var rebuildRoutesMessages = DashboardZWaveJSPreviewFixtures.rebuildRoutesMessages
    /// What `zwave_js/node_status` says of any device.
    public var nodeStatus: HADashboardValue = ["node_id": 12, "ready": true, "status": 3]
    /// What `zwave_js/node_alerts` says of any device; refused when `nil`.
    public var nodeAlerts: HADashboardValue?
    /// What the subscription to a device's statistics sends; nothing when `nil`.
    public var nodeStatistics: HADashboardValue?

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
            return .success(nodeStatus)
        case .nodeAlerts:
            return nodeAlerts.map { .success($0) } ?? .failure(DashboardPanelError(message: nil))
        case .nodeMetadata:
            return .success([
                "node_id": 12, "exclusion": "Press the button on the device three times within 1.5 seconds.",
                "inclusion": "Press the button on the device three times within 1.5 seconds.", "manual": "",
                "wakeup": "", "reset": "", "device_database_url": "https://devices.zwave-js.io/?jumpTo=0x0086:0x0002",
            ])
        case .beginRebuildingRoutes, .stopRebuildingRoutes, .stopInclusion, .stopExclusion, .cancelSecureBootstrapS2,
             .grantSecurityClasses, .validateDSKAndEnterPIN:
            return .success(true)
        case .supportsFeature:
            return .success(["supported": .bool(supportsSmartStart)])
        case .configParameters:
            return .success(DashboardZWaveJSPreviewFixtures.configParameters)
        case .nodeCapabilities:
            return .success(DashboardZWaveJSPreviewFixtures.nodeCapabilities)
        case .setConfigParameter:
            return .success(["value_id": "5-112-0-1", "status": "queued"])
        case .rawConfigParameter:
            return .success(["value": 7])
        case .setRawConfigParameter, .invokeCCApi, .refreshNodeValues, .refreshNodeCCValues:
            return .success(.null)
        case .rebuildNodeRoutes:
            return .success(true)
        case .tryParseDSKFromQRCode:
            return .success(.null)
        case .parseQRCode:
            return .success([
                "version": 1, "securityClasses": [0, 1], "dsk": "12345-54321-11111-22222-33333-44444-55555-66666",
                "genericDeviceClass": 16, "specificDeviceClass": 1, "installerIconType": 1792, "manufacturerId": 134,
                "productType": 3, "productId": 175, "applicationVersion": "1.4", "supportedProtocols": [0, 1],
            ])
        case .lookupDevice:
            return .success(["label": "ZWA023", "description": "Smart Switch 7", "manufacturer": "Aeotec Ltd."])
        case .provisionSmartStartNode:
            return .success("zwave-provisioned")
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
        case .addNode:
            return stream(addNodeMessages, staysOpen: true)
        case .refreshNodeInfo:
            return stream(DashboardZWaveJSPreviewFixtures.reinterviewMessages, staysOpen: false)
        case .removeNode, .removeFailedNode:
            return stream(removeNodeMessages, staysOpen: false)
        case .rebuildRoutesProgress:
            return stream(rebuildRoutesMessages, staysOpen: true)
        case .nodeStatistics:
            return stream(nodeStatistics.map { [$0] } ?? [], staysOpen: true)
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
