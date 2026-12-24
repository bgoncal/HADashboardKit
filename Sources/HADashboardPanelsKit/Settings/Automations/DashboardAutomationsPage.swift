import HADashboardUIKit
import SwiftUI

/// The automations, scenes or scripts page of Home Assistant's settings (`ha-automation-picker`,
/// `ha-scene-dashboard`, `ha-script-picker`), drawn the way the app's settings are: each with when
/// it last ran, grouped by category, an automation with its switch, a scene with Activate and a
/// script with Run. A row pushes a read-only page about it, which leads to its editor; the bar's
/// plus creates one, in the editor at its address.
public struct DashboardAutomationsPage<Host: DashboardPanelsHost>: View {
    @Environment(\.dashboardPanelStrings) private var strings
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var host: Host
    /// The states as they are: a row's switch and when it last ran follow them.
    @ObservedObject private var states: DashboardStateStore
    private let kind: ConfigAutomationKind
    @State private var registries: ConfigRegistries?
    @State private var categories: [ConfigCategory] = []
    @State private var hasFailed = false
    /// The server's version, which says what documentation to open.
    @State private var version: String?
    @State private var query = ""

    public init(host: Host, kind: ConfigAutomationKind) {
        self.host = host
        self.states = host.context.states
        self.kind = kind
    }

    private var title: String {
        switch kind {
        case .automation: strings.config.automationsTitle
        case .scene: strings.config.scenesTitle
        case .script: strings.config.scriptsTitle
        }
    }

    public var body: some View {
        Group {
            if let registries {
                list(AutomationsTable(
                    kind: kind,
                    registries: registries,
                    hass: context.hass,
                    live: { states.entity($0).map(AutomationsLiveState.init(entity:)) },
                    name: context.entityName
                ))
            } else if hasFailed {
                HAEmptyStateView(icon: .alertCircleOutlineIcon, description: strings.config.loadFailed) {}
            } else {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                DashboardAutomationCreateButton(host: host, kind: kind)
            }
            ToolbarItem(placement: .topBarTrailing) {
                NavigationLink {
                    DashboardCategoriesPage(host: host, scope: kind.categoryScope)
                        .modifier(host.surroundings())
                } label: {
                    Label(strings.config.categoriesTitle, systemSymbol: .tag)
                }
            }
        }
        .task(id: kind) {
            await load()
        }
    }

    private func list(_ table: AutomationsTable) -> some View {
        let groups = table.groups(matching: query, categories: categories)
        let search = switch kind {
        case .automation: strings.config.automationsSearch(table.rows.count)
        case .scene: strings.config.scenesSearch(table.rows.count)
        case .script: strings.config.scriptsSearch(table.rows.count)
        }
        return HAInsetList {
            if table.rows.isEmpty {
                DashboardAutomationsEmptyView(kind: kind, version: version)
                    .listRowBackground(Color.clear)
            } else if groups.isEmpty {
                Section {
                    DashboardConfigEmptyRow(text: strings.config.noResults)
                }
            }
            ForEach(groups) { group in
                Section {
                    ForEach(group.rows) { row in
                        NavigationLink {
                            DashboardAutomationDetailPage(host: host, entityId: row.entityId)
                                .modifier(host.surroundings())
                        } label: {
                            DashboardAutomationRow(kind: kind, row: row)
                        }
                    }
                } header: {
                    if categories.isEmpty {
                        EmptyView()
                    } else if let category = group.category {
                        Label {
                            Text(category.name)
                        } icon: {
                            if let icon = category.icon {
                                MaterialDesignIconsImage(
                                    icon: MaterialDesignIcons(serversideValueNamed: icon, fallback: .tagIcon),
                                    size: 16
                                )
                            }
                        }
                    } else {
                        Text(strings.config.ungrouped)
                    }
                }
            }
        }
        .searchable(text: $query, prompt: search)
        .refreshable {
            await load()
        }
    }

    private func load() async {
        let loaded = await ConfigRegistries.load(from: host)
        let loadedCategories = await host.config(.categories(scope: kind.categoryScope), ConfigCategory.list(from:))
        hasFailed = loaded == nil
        registries = loaded ?? registries
        categories = loadedCategories ?? categories
        if case let .success(configuration) = await host.system(.coreConfiguration) {
            version = configuration["version"]?.stringValue
        }
    }
}

#Preview {
    NavigationStack {
        DashboardAutomationsPage(
            host: DashboardPanelsPreviewHost(context: DashboardConfigPreviewFixtures.context),
            kind: .automation
        )
    }
    .environmentObject(DashboardConfigPreviewFixtures.context)
}
