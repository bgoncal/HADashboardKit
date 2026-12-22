import HADashboardUIKit
import SwiftUI

/// What the integrations of a device add to its page (the frontend's `integration-elements`), as
/// sections of the page's list: each integration's alerts, what it says of the device under the
/// title of its block, and what it offers to do with it. A dialog opens as a sheet; what takes the
/// device away asks first, as the frontend asks.
struct IntegrationDeviceSections<Host: DashboardIntegrationsHost>: View {
    @Environment(\.dashboardIntegrationsStrings) private var strings
    @Environment(\.dashboardPanelNow) private var now
    @Environment(\.locale) private var locale
    @Environment(\.dismiss) private var dismiss
    @StateObject private var model: IntegrationDeviceElementsModel<Host>

    init(host: Host, device: ConfigDevice, domains: [String]) {
        _model = StateObject(wrappedValue: IntegrationDeviceElementsModel(host: host, device: device, domains: domains))
    }

    var body: some View {
        let blocks = model.blocks(strings: strings, lastSeen: lastSeen)
        // The page presents from one row, whichever block it is in.
        let presenter = blocks.first { !$0.actions.isEmpty }?.actions.first?.id
        ForEach(blocks) { block in
            if !block.alerts.isEmpty {
                Section {
                    ForEach(block.alerts) { alert in
                        HAAlertView(alert.text, alertType: alert.level)
                            .listRowInsets(EdgeInsets())
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.hidden)
                    }
                }
            }
            Section(block.title) {
                ForEach(block.rows) { row in
                    LabeledContent(row.label, value: row.value)
                        .textSelection(.enabled)
                }
                ForEach(block.actions) { action in
                    IntegrationElementRow(
                        action: action,
                        onUnavailable: { model.host.presentUnavailable(action.title) },
                        perform: { model.perform(action, strings: strings) { dismiss() } }
                    )
                    .modifier(IntegrationDevicePresentations(model: model, isPresenter: action.id == presenter))
                }
            }
        }
    }

    /// When a Zigbee device was last heard, as its own page writes it: how long ago.
    private func lastSeen(_ text: String) -> String {
        guard let date = BackupsInfo.date(from: text) ?? BackupsInfo.date(from: text + "Z") else {
            return text
        }
        let formatter = RelativeDateTimeFormatter()
        formatter.locale = locale
        return formatter.localizedString(for: date, relativeTo: now ?? Date())
    }
}

#Preview {
    let host = DashboardIntegrationsPreviewFixtures.host()
    return NavigationStack {
        List {
            IntegrationDeviceSections(
                host: host,
                device: ConfigDevice(
                    id: "plug",
                    name: "Plug",
                    connections: [["zigbee", DashboardZHAPreviewFixtures.plugIEEE]]
                ),
                domains: ["zha", "mqtt"]
            )
        }
    }
    .integrationsDestination(host: host)
    .environmentObject(host.context)
}
