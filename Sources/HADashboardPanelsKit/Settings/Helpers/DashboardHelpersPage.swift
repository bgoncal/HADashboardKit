import HADashboardUIKit
import SwiftUI

/// The helpers page of Home Assistant's settings (`ha-config-helpers`), drawn the way the app's
/// settings are: each helper with its type, searched. A helper pushes its settings, and one whose
/// integration could not set it up opens its options, as in the frontend.
///
/// "Create helper" lists the helpers the server sets up and runs the flow of the one picked; those
/// the frontend creates with a form of its own have no native version yet.
public struct DashboardHelpersPage<Host: DashboardPanelsHost>: View {
    @Environment(\.dashboardPanelStrings) private var strings
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var host: Host
    @State private var registries: ConfigRegistries?
    @State private var helperEntries: [ConfigEntry] = []
    @State private var integrations = HelperIntegrations()
    @State private var hasFailed = false
    @State private var query = ""
    @State private var isCreating = false
    @State private var optionsFlow: DataEntryFlowStart?

    public init(host: Host) {
        self.host = host
    }

    public var body: some View {
        Group {
            if let registries {
                list(HelpersTable(
                    registries: registries,
                    helperEntries: helperEntries,
                    integrations: integrations,
                    hass: context.hass,
                    // The states as they are: the snapshot does not keep these attributes.
                    attributes: { context.states.entity($0)?.attributes.dictionary[$1] as? Bool },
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
        .dashboardDataEntryFlow(host: host, start: $optionsFlow) { _ in
            Task { await load() }
        }
        .task {
            await load()
        }
    }

    private func list(_ table: HelpersTable) -> some View {
        let rows = table.rows.filter { $0.matches(query) }
        return HAInsetList {
            Section {
                if rows.isEmpty {
                    DashboardConfigEmptyRow(text: query.isEmpty ? strings.config.helpersNone : strings.config.noResults)
                }
                ForEach(rows) { row in
                    link(to: row)
                }
            }
        }
        .searchable(text: $query, prompt: strings.config.helpersSearch(table.rows.count))
        .refreshable {
            await load()
        }
    }

    @ViewBuilder
    private func link(to row: HelpersTableRow) -> some View {
        if let entityId = row.entityId {
            NavigationLink {
                // A helper the frontend edits with a form of its own opens that form.
                if let form = RegistriesHelperLink.page(host: host, row: row) {
                    form
                        .modifier(host.surroundings())
                } else {
                    DashboardMoreInfoSettingsScreen(entityId: entityId)
                        .modifier(host.surroundings())
                }
            } label: {
                DashboardHelperRow(row: row)
            }
        } else {
            Button {
                optionsFlow = .options(entryId: row.id, domain: row.type)
            } label: {
                DashboardHelperRow(row: row)
            }
            .buttonStyle(.plain)
        }
    }

    private func load() async {
        let loaded = await ConfigRegistries.load(from: host)
        let entries = await host.config(.configEntries(types: [.helper]), ConfigEntry.list(from:))
        await loadIntegrations()
        hasFailed = loaded == nil
        registries = loaded ?? registries
        helperEntries = entries ?? helperEntries
    }

    private func loadIntegrations() async {
        guard let pagesHost = host as? any DashboardSystemPagesHost,
              case let .success(manifests) = await pagesHost.systemPages(.integrationManifests),
              case let .success(sources) = await pagesHost.systemPages(.entitySources) else {
            return
        }
        integrations = HelperIntegrations(manifests: manifests, entitySources: sources)
    }
}

#Preview {
    NavigationStack {
        DashboardHelpersPage(host: DashboardPanelsPreviewHost(context: DashboardConfigPreviewFixtures.context))
    }
    .environmentObject(DashboardConfigPreviewFixtures.context)
}
