import HADashboardUIKit
import SwiftUI

/// Presents what a device's integrations open from its page: their dialogs as sheets, each in a
/// navigation stack of its own with the host's surroundings, the question asked before a device
/// is taken away, and what the server refused. Only the row that is the presenter presents, so
/// one sheet opens however many rows the page has; the page reads the device again once a sheet
/// is closed.
struct IntegrationDevicePresentations<Host: DashboardIntegrationsHost>: ViewModifier {
    @ObservedObject var model: IntegrationDeviceElementsModel<Host>
    let isPresenter: Bool

    func body(content: Content) -> some View {
        if isPresenter {
            content
                .sheet(item: $model.sheet, onDismiss: {
                    Task { await model.load() }
                }, content: { sheet in
                    NavigationStack {
                        page(sheet)
                    }
                    .modifier(model.host.surroundings())
                })
                .integrationConfirmation($model.confirmation)
                .integrationError($model.error)
        } else {
            content
        }
    }

    private func page(_ sheet: IntegrationDeviceSheet) -> AnyView {
        let host = model.host
        let deviceId = model.device.id
        return switch sheet {
        case let .zhaReconfigure(device):
            AnyView(ZHAReconfigureSheet(host: host, device: device))
        case let .zwaveAddNode(entryId, longRangeSupported):
            AnyView(ZWaveJSAddNodeSheet(host: host, entryId: entryId, longRangeSupported: longRangeSupported))
        case .zwaveReinterview:
            AnyView(ZWaveJSReinterviewNodeSheet(host: host, deviceId: deviceId))
        case .zwaveRefreshValues:
            AnyView(ZWaveJSRefreshNodeValuesSheet(host: host, deviceId: deviceId))
        case .zwaveRebuildRoutes:
            AnyView(ZWaveJSRebuildNodeRoutesSheet(host: host, deviceId: deviceId))
        case .zwaveStatistics:
            AnyView(ZWaveJSNodeStatisticsSheet(host: host, deviceId: deviceId))
        case let .zwaveRemove(entryId):
            AnyView(ZWaveJSRemoveNodeSheet(host: host, entryId: entryId, deviceId: deviceId))
        case let .zwaveHardReset(entryId):
            AnyView(ZWaveJSHardResetControllerSheet(host: host, entryId: entryId))
        case .matterOpenCommissioningWindow:
            AnyView(MatterOpenCommissioningWindowSheet(host: host, deviceId: deviceId))
        case .matterManageFabrics:
            AnyView(MatterManageFabricsSheet(host: host, deviceId: deviceId))
        case .matterReinterview:
            AnyView(MatterReinterviewNodeSheet(host: host, deviceId: deviceId))
        case .matterPing:
            AnyView(MatterPingNodeSheet(host: host, deviceId: deviceId))
        case .mqttDebugInfo:
            AnyView(MQTTDeviceDebugInfoSheet(host: host, deviceId: deviceId))
        }
    }
}
