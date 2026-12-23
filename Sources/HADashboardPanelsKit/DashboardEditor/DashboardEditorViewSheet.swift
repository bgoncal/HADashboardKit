import HADashboardRuntimeKit
import HADashboardUIKit
import SwiftUI

/// The settings of a view (the "Settings" of `hui-dialog-edit-view`), or of one to be added.
struct DashboardEditorViewSheet<Host: DashboardEditorHost>: View {
    @EnvironmentObject private var model: DashboardEditorModel
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.locale) private var locale
    @Environment(\.dismiss) private var dismiss
    @State private var draft: DashboardViewDraft
    /// The address follows the title until it is written by hand.
    @State private var pathFollowsTitle: Bool
    @State private var themes: [String] = []
    @State private var problem: String?

    private let host: Host
    /// Which view, `nil` for a new one.
    private let index: Int?
    private let original: DashboardViewDraft

    init(host: Host, index: Int?, view: HADashboardValue?) {
        let draft = DashboardViewDraft(view: view)
        self.host = host
        self.index = index
        original = draft
        _draft = State(initialValue: draft)
        _pathFollowsTitle = State(initialValue: view == nil)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: DesignSystem.Spaces.three) {
                    if let problem {
                        HAAlertView(problem, alertType: .error)
                    }
                    names
                    layout
                    if draft.type == .sections {
                        sections
                    }
                    if let index {
                        Button(model.strings.deleteView, role: .destructive) {
                            dismiss()
                            model.ask(.deleteView(index))
                        }
                        .buttonStyle(.negativeButton)
                    }
                }
                .padding(DesignSystem.Spaces.two)
            }
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .interactiveDismissDisabled(isChanged)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(model.strings.cancel) {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(model.strings.save) {
                        problem = model.save(draft, viewIndex: index)
                        if problem == nil {
                            dismiss()
                        }
                    }
                    .disabled(!isChanged || draft.pathProblem != nil)
                }
            }
        }
        .task {
            await loadThemes()
        }
    }

    private var isChanged: Bool {
        draft != original
    }

    private var title: String {
        guard index != nil else {
            return model.strings.addView
        }
        return original.title.isEmpty
            ? model.strings.viewConfiguration
            : model.strings.namedViewConfiguration(original.title)
    }

    @ViewBuilder
    private var names: some View {
        HAInput(label: model.strings.title, text: Binding(get: { draft.title }, set: setTitle))
        HAIconPicker(label: model.strings.icon, value: draft.icon) { icon in
            draft.icon = icon
        }
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.half) {
            HAInput(
                label: model.strings.url,
                text: Binding(
                    get: { draft.path },
                    set: { path in
                        // The field writes back what it was given when it is only looked at.
                        guard path != draft.path else {
                            return
                        }
                        draft.path = path
                        pathFollowsTitle = false
                    }
                ),
                keepsCase: true
            )
            switch draft.pathProblem {
            case .invalid: HAInputHelperText(model.strings.invalidURL, isError: true)
            case .number: HAInputHelperText(model.strings.numberURL, isError: true)
            case nil: HAInputHelperText(model.strings.urlHelper)
            }
        }
        HAPickerField(
            label: model.strings.theme,
            value: draft.theme,
            items: themes.map { HAPickerItem(id: $0, primary: $0) }
        ) { theme in
            draft.theme = theme
        }
    }

    @ViewBuilder
    private var layout: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
            Text(model.strings.layout)
                .haFont(.headline)
            if draft.typeChoices.count > 1 {
                HASelectBox(
                    options: draft.typeChoices.map { type in
                        HASelectBoxOption(id: type.rawValue, label: model.strings.layoutName(type))
                    },
                    selection: Binding(
                        get: { draft.type.rawValue },
                        set: { type in
                            draft.type = type.flatMap(HADashboardViewType.init(rawValue:)) ?? draft.type
                        }
                    )
                )
            } else {
                Text(model.strings.layoutName(draft.type))
                if draft.type == .sections {
                    HAInputHelperText(model.strings.layoutCannotChange)
                }
            }
        }
        HASwitchField(
            label: model.strings.showIconAndTitle,
            helper: model.strings.showIconAndTitleHelper,
            isOn: $draft.showsIconAndTitle
        )
        HASwitchField(label: model.strings.subview, helper: model.strings.subviewHelper, isOn: $draft.isSubview)
    }

    private var sections: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
            Text(model.strings.sectionsSettings)
                .haFont(.headline)
            HANumberInput(
                label: model.strings.maxColumns,
                value: Binding(
                    get: { Double(draft.maxColumns) },
                    set: { draft.maxColumns = $0.map { Int($0) } ?? draft.maxColumns }
                ),
                minimum: 1,
                maximum: 10
            )
            HASwitchField(
                label: model.strings.densePlacement,
                helper: model.strings.densePlacementHelper,
                isOn: $draft.isDense
            )
            HASwitchField(
                label: model.strings.topMargin,
                helper: model.strings.topMarginHelper,
                isOn: $draft.hasTopMargin
            )
        }
    }

    private func setTitle(_ title: String) {
        guard title != draft.title else {
            return
        }
        draft.title = title
        if pathFollowsTitle {
            draft.path = DashboardViewDraft.path(forTitle: title)
        }
    }

    /// The themes there are to pick. Without them the view keeps the one it has.
    private func loadThemes() async {
        guard let answer = try? await host.profile(.themes).get() else {
            return
        }
        themes = ProfileThemeOptions(
            themes: DashboardThemes(value: answer),
            saved: nil,
            isDark: colorScheme == .dark,
            language: locale.identifier
        ).names
    }
}

#Preview {
    DashboardEditorViewSheet(
        host: DashboardPanelsPreviewHost(),
        index: 0,
        view: DashboardEditorDemoFixtures.sectionsView
    )
    .dashboardEditorPreview()
}
