import HADashboardRuntimeKit
import HADashboardUIKit
import SwiftUI

/// Which view a card is to be moved to (`hui-dialog-select-view`): the views of this dashboard, or of
/// another the server keeps.
struct DashboardEditorViewPickerSheet<Host: DashboardEditorHost>: View {
    @EnvironmentObject private var model: DashboardEditorModel
    @Environment(\.dismiss) private var dismiss
    @State private var dashboards: [HAPickerItem] = []
    @State private var selection: String
    /// The configuration of the dashboard that is chosen, when it is another one.
    @State private var other: DashboardDocument?
    @State private var problem: String?
    @State private var isMoving = false

    private let host: Host
    /// The dashboard being edited.
    private let current: String
    private let card: DashboardConfigPath

    init(host: Host, urlPath: String?, card: DashboardConfigPath) {
        let current = DashboardEditorAddress.name(of: urlPath)
        self.host = host
        self.current = current
        self.card = card
        _selection = State(initialValue: current)
    }

    var body: some View {
        NavigationStack {
            HAInsetList {
                if dashboards.count > 1 {
                    Section {
                        HAPickerField(
                            label: model.strings.dashboard,
                            value: selection,
                            items: dashboards,
                            isRequired: true
                        ) { dashboard in
                            selection = dashboard ?? current
                        }
                    }
                }
                Section {
                    views
                } header: {
                    Text(model.strings.viewsHeading(name))
                }
            }
            .disabled(isMoving)
            .navigationTitle(model.strings.moveCardHeader)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    CloseButton()
                }
            }
        }
        .task {
            await loadDashboards()
        }
        .task(id: selection) {
            await loadViews()
        }
    }

    private var name: String {
        dashboards.first { $0.id == selection }?.primary ?? model.document.title ?? selection
    }

    private var document: DashboardDocument? {
        selection == current ? model.document : other
    }

    @ViewBuilder
    private var views: some View {
        if let problem {
            HAAlertView(problem, alertType: .error)
        } else if let document {
            if document.views.isEmpty {
                Text(model.strings.noViews)
                    .haTextStyle(.secondary)
            }
            ForEach(Array(document.views.enumerated()), id: \.offset) { index, view in
                Button {
                    Task {
                        await move(toView: index)
                    }
                } label: {
                    row(view)
                }
            }
        } else {
            ProgressView()
                .frame(maxWidth: .infinity)
        }
    }

    private func row(_ view: HADashboardValue) -> some View {
        let name = [view["title"]?.stringValue, view["path"]?.stringValue].compactMap { $0 }.first { !$0.isEmpty }
        return HStack(spacing: DesignSystem.Spaces.oneAndHalf) {
            if let icon = view["icon"]?.stringValue {
                MaterialDesignIconsImage(
                    icon: MaterialDesignIcons(serversideValueNamed: icon, fallback: .viewDashboardIcon),
                    size: 24
                )
                .accessibilityHidden(true)
            }
            Text(name ?? model.strings.unnamedView)
            if view["strategy"] != nil {
                Text("(\(model.strings.strategyView))")
                    .haTextStyle(.secondary)
            }
        }
        .haTextStyle(.primary)
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
    }

    private func move(toView index: Int) async {
        isMoving = true
        defer { isMoving = false }
        let target = selection == current ? nil : other.map {
            (urlPath: DashboardEditorAddress.urlPath(of: selection), document: $0)
        }
        dismiss()
        await model.moveCard(card, toView: index, of: target)
    }

    /// The dashboards the server keeps, which are the ones a card can be put on.
    private func loadDashboards() async {
        async let listAnswer = host.dashboards(.dashboards)
        async let panelsAnswer = host.dashboards(.panels)
        let (list, panels) = await (try? listAnswer.get(), try? panelsAnswer.get())
        dashboards = DashboardEditorAddress.choices(dashboards: list, panels: panels, overview: model.strings.overview)
            .map { HAPickerItem(id: $0.address, primary: $0.title) }
    }

    private func loadViews() async {
        other = nil
        problem = nil
        guard selection != current else {
            return
        }
        let store = DashboardEditorServerStore(host: host, urlPath: DashboardEditorAddress.urlPath(of: selection))
        do {
            let configuration = try await store.read()
            guard !Task.isCancelled else {
                return
            }
            let document = DashboardDocument(raw: configuration)
            if document.isMadeByStrategy {
                problem = model.strings.moveCardStrategyText
            } else {
                other = document
            }
        } catch {
            problem = model.strings.noConfig
        }
    }
}

#Preview {
    DashboardEditorViewPickerSheet(
        host: DashboardEditorDemoFixtures.host(),
        urlPath: DashboardEditorDemoFixtures.urlPath,
        card: DashboardConfigPath(string: "views/0/sections/0/cards/1")
    )
    .dashboardEditorPreview()
}
