import HADashboardUIKit
import SwiftUI

/// The energy configuration of Home Assistant's settings (`ha-config-energy`): a tab each for
/// electricity, gas, water and heat, and on each a card per kind of source, the tab's fixed costs
/// and its devices, with what the server finds wrong with each item above them. An item opens its
/// editor, a swipe removes it after asking, and each card adds one of its kind.
///
/// An address that names an editor (`/config/energy/electricity/solar/new`) opens on it. The
/// meter suggestions, the card customisation and the diagnostics download of the frontend's page
/// are not offered.
public struct DashboardEnergyConfigPage<Host: DashboardDashboardsHost>: View {
    @Environment(\.dashboardsStrings) private var allStrings
    @StateObject private var model: DashboardEnergyConfigModel<Host>
    @State private var tab: EnergyConfigTab
    @State private var removing: EnergyConfigItem?
    @State private var notice: DashboardsNotice?
    private let editor: EnergyConfigRoute.Editor?

    public init(host: Host, route: EnergyConfigRoute = EnergyConfigRoute(tab: .electricity)) {
        _model = StateObject(wrappedValue: DashboardEnergyConfigModel(host: host))
        _tab = State(initialValue: route.tab == .unknown ? .electricity : route.tab)
        self.editor = route.editor
    }

    private var strings: DashboardsEnergyStrings {
        allStrings.energy
    }

    public var body: some View {
        Group {
            if let document = model.document {
                if let editor {
                    editorPage(editor, in: document)
                } else {
                    list(document)
                }
            } else if let failure = model.failure {
                DashboardSystemLoadingView(failure: .some(failure))
            } else {
                DashboardSystemLoadingView(failure: nil)
            }
        }
        .task {
            await model.load()
        }
    }

    /// The editor an address names: of the item of its key, or of a new one. An item that is not
    /// there leaves the tab's own editor for a new one, as the frontend falls back to the tab.
    private func editorPage(_ editor: EnergyConfigRoute.Editor, in document: EnergyConfigDocument) -> some View {
        let group = EnergyConfigGroup(tab: tab, kind: editor.kind)
        return DashboardEnergyConfigEditorPage(
            model: model,
            group: group,
            item: editor.isNew ? nil : document.item(in: group, key: editor.key)
        )
    }

    private func list(_ document: EnergyConfigDocument) -> some View {
        List {
            Section {
                Picker(strings.text("caption"), selection: $tab) {
                    ForEach(EnergyConfigTab.offered, id: \.self) { tab in
                        Text(strings.text("tabs.\(tab.rawValue)")).tag(tab)
                    }
                }
                .pickerStyle(.segmented)
                .labelsHidden()
            }
            .listRowBackground(Color.clear)
            .listRowInsets(EdgeInsets())
            Section {
                HAAlertView(strings.text("new_device_info"), alertType: .info)
                    .listRowInsets(EdgeInsets())
            }
            ForEach(document.groups(on: tab), id: \.self) { group in
                DashboardEnergyConfigCard(
                    model: model,
                    group: group,
                    items: document.items(in: group),
                    onRemove: { removing = $0 }
                )
            }
        }
        .listStyle(.insetGrouped)
        .refreshable {
            await model.load()
        }
        .navigationTitle(strings.text("caption"))
        .navigationBarTitleDisplayMode(.large)
        .modifier(DashboardEnergyConfigRemoval(model: model, removing: $removing, notice: $notice))
    }
}

#Preview {
    NavigationStack {
        DashboardEnergyConfigPage(host: DashboardPanelsPreviewHost())
    }
}
