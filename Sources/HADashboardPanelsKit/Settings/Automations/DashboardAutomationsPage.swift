import HADashboardUIKit
import SwiftUI

/// The automations, scenes or scripts page of Home Assistant's settings (`ha-automation-picker`,
/// `ha-scene-dashboard`, `ha-script-picker`), drawn the way the app's settings are: each with when
/// it last ran, grouped by category, an automation with its switch, a scene with Activate and a
/// script with Run. A row pushes a read-only page about it, which leads to its editor; the bar's
/// plus creates one, from scratch or from a blueprint. Opened from a blueprint, it lists what uses the
/// blueprint until that filter is cleared (`ha-filter-blueprints`).
public struct DashboardAutomationsPage<Host: DashboardPanelsHost>: View {
    @Environment(\.dashboardPanelStrings) private var strings
    @Environment(\.dashboardAutomationsStrings) private var automationsStrings
    @Environment(\.dashboardSystemPagesStrings) private var pagesStrings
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
    /// The path of the blueprint whose users alone are listed.
    @State private var blueprint: String?
    @State private var blueprintName: String?
    /// The entities that use the blueprint, once read.
    @State private var blueprintUsers: Set<String> = []
    @State private var isCreating = false

    /// - Parameter blueprint: the path of a blueprint, to list what uses it.
    public init(host: Host, kind: ConfigAutomationKind, blueprint: String? = nil) {
        self.host = host
        self.states = host.context.states
        self.kind = kind
        _blueprint = State(initialValue: blueprint)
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
                DashboardAutomationCreateButton(host: host, kind: kind) {
                    isCreating = true
                }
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
        .modifier(DashboardAutomationCreation(host: host, kind: kind, isPresented: $isCreating))
        .task(id: kind) {
            await load()
        }
    }

    private func list(_ table: AutomationsTable) -> some View {
        let groups = table.groups(
            matching: query,
            categories: categories,
            among: blueprint == nil ? nil : blueprintUsers
        )
        let search = switch kind {
        case .automation: strings.config.automationsSearch(table.rows.count)
        case .scene: strings.config.scenesSearch(table.rows.count)
        case .script: strings.config.scriptsSearch(table.rows.count)
        }
        return HAInsetList {
            if let blueprint {
                blueprintFilter(blueprint)
            }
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

    /// The blueprint the list is filtered by, with the way to list everything again.
    private func blueprintFilter(_ path: String) -> some View {
        Section(automationsStrings.blueprints.title) {
            HStack {
                Text(blueprintName ?? path)
                Spacer(minLength: DesignSystem.Spaces.one)
                Button {
                    blueprint = nil
                } label: {
                    Label(pagesStrings.core.clearFilters, systemSymbol: .xmarkCircleFill)
                        .labelStyle(.iconOnly)
                }
                .buttonStyle(.haBorderless)
                .tint(Color(uiColor: .tertiaryLabel))
            }
        }
    }

    /// What uses the blueprint (`search/related`), and what the blueprint is called. Without an
    /// answer nothing is listed, as if nothing used it, rather than everything.
    private func loadBlueprint() async {
        guard let path = blueprint, let domain = AutomationsItemDomain(rawValue: kind.rawValue) else {
            return
        }
        let type: RelatedItemType = kind == .script ? .scriptBlueprint : .automationBlueprint
        let related = await host.config(.related(type, id: path), RelatedItems.init(value:))
        blueprintUsers = Set(related?[kind == .script ? .script : .automation] ?? [])
        if let host = host as? any DashboardAutomationsHost,
           case let .success(value) = await host.automations(.blueprints(domain: domain)) {
            blueprintName = Blueprint.list(from: value, domain: domain).first { $0.path == path }?.name
        }
    }

    private func load() async {
        await loadBlueprint()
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
