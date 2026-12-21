import HADashboardUIKit
import SwiftUI

/// The entities page of Home Assistant's settings (`ha-config-entities`), drawn the way the app's
/// settings are: every entity, the disabled ones too, searched and filtered by status as the
/// frontend's table allows on a phone, the enabled ones to begin with. An entity pushes its
/// settings.
public struct DashboardEntitiesPage<Host: DashboardPanelsHost>: View {
    @Environment(\.dashboardPanelStrings) private var strings
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var host: Host
    @State private var registries: ConfigRegistries?
    @State private var hasFailed = false
    @State private var query = ""
    @State private var status = EntityStatusFilter.defaultSelection
    /// Only the entities of one integration's entry, as an integration's page opens them.
    private let configEntryId: String?

    public init(host: Host, configEntryId: String? = nil) {
        self.host = host
        self.configEntryId = configEntryId
    }

    public var body: some View {
        Group {
            if let registries {
                list(table(registries))
            } else if hasFailed {
                HAEmptyStateView(icon: .alertCircleOutlineIcon, description: strings.config.loadFailed) {}
            } else {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .navigationTitle(strings.config.entitiesTitle)
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Section(strings.config.status) {
                        ForEach(EntityStatusFilter.allCases, id: \.self) { option in
                            DashboardConfigMenuCheck(title: title(of: option), isOn: Binding(
                                get: { status.contains(option) },
                                set: { isOn in
                                    if isOn {
                                        status.insert(option)
                                    } else {
                                        status.remove(option)
                                    }
                                }
                            ))
                        }
                    }
                } label: {
                    Label(strings.config.filters, systemSymbol: .line3HorizontalDecrease)
                }
            }
        }
        .task {
            await load()
        }
    }

    private func table(_ registries: ConfigRegistries) -> EntitiesTable {
        let scoped = configEntryId.map { entryId in
            ConfigRegistries(
                devices: registries.devices,
                entities: registries.entities.filter { $0.configEntryId == entryId },
                configEntries: registries.configEntries
            )
        } ?? registries
        return EntitiesTable(
            registries: scoped,
            hass: context.hass,
            stateIds: configEntryId == nil ? context.hass.entityIds : [],
            state: context.states.entity,
            name: { entityId, entity in context.presenter.name(entityId: entityId, entity: entity) },
            integrationName: context.presenter.integrationName
        )
    }

    private func list(_ table: EntitiesTable) -> some View {
        let rows = table.rows(matching: query, status: status)
        return List {
            Section {
                if rows.isEmpty {
                    DashboardConfigEmptyRow(
                        text: query.isEmpty ? strings.config.entitiesNoEntities : strings.config
                            .noResults
                    )
                }
                ForEach(rows) { row in
                    NavigationLink {
                        DashboardMoreInfoSettingsScreen(entityId: row.entityId)
                            .modifier(host.surroundings())
                    } label: {
                        DashboardEntityRow(row: row, status: row.status.map(title(of:)))
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .searchable(text: $query, prompt: strings.config.entitiesSearch(table.rows.count))
        .refreshable {
            await load()
        }
    }

    private func title(of status: EntityStatusFilter) -> String {
        switch status {
        case .available: strings.config.statusAvailable
        case .unavailable: strings.config.statusUnavailable
        case .enabled: strings.config.statusEnabled
        case .disabled: strings.config.statusDisabled
        case .visible: strings.config.statusVisible
        case .hidden: strings.config.statusHidden
        case .readOnly: strings.config.statusReadOnly
        case .restored: strings.config.statusNotProvided
        }
    }

    private func load() async {
        let loaded = await ConfigRegistries.load(from: host)
        hasFailed = loaded == nil
        registries = loaded ?? registries
    }
}

#Preview {
    NavigationStack {
        DashboardEntitiesPage(host: DashboardPanelsPreviewHost(context: DashboardConfigPreviewFixtures.context))
    }
    .environmentObject(DashboardConfigPreviewFixtures.context)
}
