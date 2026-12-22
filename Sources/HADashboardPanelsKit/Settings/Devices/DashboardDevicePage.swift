import HADashboardUIKit
import SwiftUI

/// A device's page of Home Assistant's settings (`ha-config-device-page`), drawn the way the
/// app's settings are: what the device is, the integrations that provide it, its entities sorted
/// as the frontend sorts them (controls, sensors, configuration, diagnostic…), the devices
/// connected through it, and its automations, scenes and scripts.
public struct DashboardDevicePage<Host: DashboardPanelsHost>: View {
    @Environment(\.dashboardPanelStrings) private var strings
    @Environment(\.dashboardIntegrationElements) private var elements
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var host: Host
    private let deviceId: String
    @State private var registries: ConfigRegistries?
    @State private var related = RelatedItems()
    @State private var hasFailed = false

    public init(host: Host, deviceId: String) {
        self.host = host
        self.deviceId = deviceId
    }

    public var body: some View {
        let device = registries?.device(deviceId)
        Group {
            if let registries, let device {
                list(device, registries: registries)
            } else if registries != nil {
                HAEmptyStateView(icon: .devicesIcon, description: strings.config.deviceNotFound) {}
            } else if hasFailed {
                HAEmptyStateView(icon: .alertCircleOutlineIcon, description: strings.config.loadFailed) {}
            } else {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .navigationTitle(device.map { $0.displayName ?? strings.config.unnamedDevice } ?? "")
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            if let url = device?.configurationURL.flatMap(URL.init(string:)), url.scheme?.hasPrefix("http") == true {
                ToolbarItem(placement: .topBarTrailing) {
                    Link(destination: url) {
                        Label(strings.config.deviceVisit, systemSymbol: .arrowUpRightSquare)
                    }
                }
            }
        }
        .task(id: deviceId) {
            await load()
        }
    }

    private func list(_ device: ConfigDevice, registries: ConfigRegistries) -> some View {
        let entities = registries.entities(ofDevice: device.id)
        let connected = registries.devices.filter { $0.viaDeviceId == device.id }
        let children = registries.devices.filter { $0.parentDeviceId == device.id }
        return List {
            if let disabledBy = device.disabledBy {
                Section {
                    Label {
                        Text(strings.config.deviceDisabledBy(device.isService, disabledBy))
                    } icon: {
                        Image(systemSymbol: .exclamationmarkTriangleFill)
                            .foregroundStyle(Color.haWarningColor)
                    }
                }
            }
            DashboardDeviceInfoSection(host: host, device: device, registries: registries)
            if let integrations = elements.devicePage(
                device,
                device.orderedConfigEntries.compactMap { registries.entry($0)?.domain }
            ) {
                integrations
            }
            Section(strings.config.columnIntegration) {
                ForEach(device.orderedConfigEntries, id: \.self) { entryId in
                    if let entry = registries.entry(entryId) {
                        DashboardConfigEntryLink(host: host, entry: entry)
                    }
                }
            }
            if entities.isEmpty {
                Section(strings.config.entitiesControl) {
                    DashboardConfigEmptyRow(text: strings.config.entitiesNone)
                }
            }
            ForEach(DeviceEntityCategory.allCases, id: \.self) { category in
                let inCategory = entities.filter { DeviceEntityCategory(entity: $0) == category }
                if !inCategory.isEmpty {
                    DashboardDeviceEntitiesSection(title: title(of: category), entities: inCategory)
                }
            }
            if !children.isEmpty {
                Section(strings.config.deviceChildDevices) {
                    ForEach(children) { child in
                        DashboardDeviceLink(host: host, device: child, registries: registries)
                    }
                }
            }
            if !connected.isEmpty {
                Section(strings.config.deviceConnectedDevices) {
                    ForEach(connected) { child in
                        DashboardDeviceLink(host: host, device: child, registries: registries)
                    }
                }
            }
            DashboardRelatedAutomationsSections(host: host, related: related)
        }
        .listStyle(.insetGrouped)
        .refreshable {
            await load()
        }
    }

    private func title(of category: DeviceEntityCategory) -> String {
        switch category {
        case .control: strings.config.entitiesControl
        case .sensor: strings.config.entitiesSensor
        case .notify: strings.config.entitiesNotify
        case .event: strings.config.entitiesEvent
        case .assist: strings.config.entitiesAssist
        case .config: strings.config.entitiesConfig
        case .diagnostic: strings.config.entitiesDiagnostic
        }
    }

    private func load() async {
        let loaded = await ConfigRegistries.load(from: host)
        let relatedItems = await host.config(.related(.device, id: deviceId), RelatedItems.init(value:))
        hasFailed = loaded == nil
        registries = loaded ?? registries
        related = relatedItems ?? related
    }
}

#Preview {
    NavigationStack {
        DashboardDevicePage(
            host: DashboardPanelsPreviewHost(context: DashboardConfigPreviewFixtures.context),
            deviceId: "ceiling_light"
        )
    }
    .environmentObject(DashboardConfigPreviewFixtures.context)
}
