import HADashboardUIKit
import SwiftUI

/// The helpers page of Home Assistant's settings (`ha-config-helpers`), drawn the way the app's
/// settings are: each helper with its type, searched. A helper pushes its settings.
///
/// Creating a helper is a dialog or a flow of the server's, which has no native version: the
/// page offers none.
public struct DashboardHelpersPage<Host: DashboardPanelsHost>: View {
    @Environment(\.dashboardPanelStrings) private var strings
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var host: Host
    @State private var registries: ConfigRegistries?
    @State private var helperEntries: [ConfigEntry] = []
    @State private var hasFailed = false
    @State private var query = ""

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
                        DashboardMoreInfoSettingsScreen(entityId: row.entityId)
                            .modifier(host.surroundings())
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
