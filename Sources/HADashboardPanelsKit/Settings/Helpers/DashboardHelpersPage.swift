import HADashboardUIKit
import SwiftUI

/// The helpers page of Home Assistant's settings (`ha-config-helpers`), drawn the way the app's
/// settings are: each helper with its type, searched. A helper pushes its settings.
///
/// "Create helper" lists the helpers the server sets up and runs the flow of the one picked; those
/// the frontend creates with a form of its own have no native version yet.
public struct DashboardHelpersPage<Host: DashboardPanelsHost>: View {
    @Environment(\.dashboardPanelStrings) private var strings
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var host: Host
    @State private var registries: ConfigRegistries?
    @State private var helperEntries: [ConfigEntry] = []
    @State private var hasFailed = false
    @State private var query = ""
    @State private var isCreating = false

    public init(host: Host) {
        self.host = host
    }

    public var body: some View {
        Group {
            if let registries {
                list(HelpersTable(
                    registries: registries,
                    helperEntries: helperEntries,
                    hass: context.hass,
                    // The states as they are: the snapshot does not keep `editable`.
                    isEditable: { context.states.entity($0)?.attributes.dictionary["editable"] as? Bool },
                    name: context.entityName
                ))
            } else if hasFailed {
                HAEmptyStateView(icon: .alertCircleOutlineIcon, description: strings.config.loadFailed) {}
            } else {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .navigationTitle(strings.config.helpersTitle)
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    isCreating = true
                } label: {
                    Label(strings.flow.createHelper, systemSymbol: .plus)
                }
                .sheet(isPresented: $isCreating) {
                    NavigationStack {
                        if let add = RegistriesHelperLink.addPage(host: host, onFinish: { Task { await load() } }) {
                            add
                        } else {
                            DashboardCreateHelperPage(host: host) { _ in
                                Task { await load() }
                            }
                        }
                    }
                    .modifier(host.surroundings())
                }
            }
        }
        .task {
            await load()
        }
    }

    private func list(_ table: HelpersTable) -> some View {
        let rows = table.rows.filter { $0.matches(query) }
        return List {
            Section {
                if rows.isEmpty {
                    DashboardConfigEmptyRow(text: query.isEmpty ? strings.config.helpersNone : strings.config.noResults)
                }
                ForEach(rows) { row in
                    NavigationLink {
                        // A helper the frontend edits with a form of its own opens that form.
                        if let form = RegistriesHelperLink.page(host: host, row: row) {
                            form
                                .modifier(host.surroundings())
                        } else {
                            DashboardMoreInfoSettingsScreen(entityId: row.entityId)
                                .modifier(host.surroundings())
                        }
                    } label: {
                        DashboardConfigRow(title: row.name, lines: [row.entityId, type(of: row)]) {
                            DashboardConfigIcon(icon: context.presenter.icon(
                                entityId: row.entityId,
                                entity: context.states.entity(row.entityId)
                            ))
                        } trailing: {
                            if !row.isEditable {
                                Image(systemSymbol: .pencilSlash)
                                    .foregroundStyle(Color(uiColor: .tertiaryLabel))
                            }
                        }
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .searchable(text: $query, prompt: strings.config.helpersSearch(table.rows.count))
        .refreshable {
            await load()
        }
    }

    private func type(of row: HelpersTableRow) -> String {
        HelperDomain(rawValue: row.type).map(strings.config.helperType) ?? context.presenter.integrationName(row.type)
    }

    private func load() async {
        let loaded = await ConfigRegistries.load(from: host)
        let entries = await host.config(.configEntries(types: [.helper]), ConfigEntry.list(from:))
        hasFailed = loaded == nil
        registries = loaded ?? registries
        helperEntries = entries ?? helperEntries
    }
}

#Preview {
    NavigationStack {
        DashboardHelpersPage(host: DashboardPanelsPreviewHost(context: DashboardConfigPreviewFixtures.context))
    }
    .environmentObject(DashboardConfigPreviewFixtures.context)
}
