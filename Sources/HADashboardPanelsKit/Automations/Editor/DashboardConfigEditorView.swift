import HADashboardUIKit
import HAKit
import SwiftUI

/// The editor of an automation or a script (`ha-automation-editor`, `ha-script-editor`), under
/// the system's bar: what is wrong at the top, then its lists of triggers, conditions and actions
/// (a script's sequence and fields), or the blueprint it is made from with its inputs, or the
/// whole as YAML. The bar saves; its menu has what the frontend's has.
struct DashboardConfigEditorView<Host: DashboardAutomationsHost>: View {
    @Environment(\.dashboardAutomationsStrings) private var strings
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var host: Host
    @StateObject private var model: DashboardAutomationEditorModel
    private let add: AutomationsAddElement?
    @State private var showsYAML = false
    /// Why the name is being asked, while it is.
    @State private var naming: DashboardAutomationNaming?
    @State private var changesMode = false
    @State private var confirmsDelete = false
    @State private var confirmsLeave = false
    @State private var confirmsMigrate = false
    @State private var showsTraces = false
    /// What a copy of this one starts with, once asked for.
    @State private var copy: HADashboardValue?
    @State private var showsCopy = false

    init(host: Host, kind: ConfigAutomationKind, source: DashboardEditorSource) {
        self.host = host
        _model = StateObject(wrappedValue: DashboardAutomationEditorModel(kind: kind, source: source) { request in
            await host.automations(request)
        })
        if case let .new(_, add) = source {
            self.add = add
        } else {
            self.add = nil
        }
    }

    private var kind: ConfigAutomationKind {
        model.kind
    }

    private var isScript: Bool {
        kind == .script
    }

    private var entity: HAEntity? {
        model.entityId(in: context).flatMap(context.states.entity)
    }

    private var title: String {
        model.config.alias ?? (isScript ? strings.editor.newScript : strings.editor.newAutomation)
    }

    var body: some View {
        let editor = strings.editor
        // Read here so the page is drawn again once a copy is asked for, and the copy's page
        // starts from it, not from what this was when the page was last drawn.
        let copy = copy
        Group {
            switch model.phase {
            case .loading:
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            case let .failed(message):
                HAEmptyStateView(
                    icon: .alertCircleOutlineIcon,
                    heading: isScript ? editor.scriptNotEditable : editor.automationNotEditable,
                    description: message
                ) {}
            case .loaded:
                content
            }
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(model.isDirty)
        .toolbar {
            if model.isDirty {
                ToolbarItem(placement: .cancellationAction) {
                    Button(editor.cancel) {
                        confirmsLeave = true
                    }
                }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button(editor.save) {
                    save()
                }
                .disabled(!model.isDirty || model.isSaving || model.phase != .loaded)
            }
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    menu
                } label: {
                    Image(systemSymbol: .ellipsisCircle)
                }
                .disabled(model.phase != .loaded)
            }
        }
        .sheet(item: $naming) { naming in
            DashboardAutomationRenameSheet(
                config: model.config,
                defaultName: isScript ? editor.newScript : editor.newAutomation,
                confirmTitle: naming == .saving ? editor.save : editor.rename
            ) { alias, description, icon in
                model.config.alias = alias
                model.config.description = description
                if isScript {
                    model.config.icon = icon
                }
                if naming == .saving {
                    Task { await model.save() }
                }
            }
            .modifier(host.surroundings())
        }
        .sheet(isPresented: $changesMode) {
            DashboardAutomationModeSheet(config: model.config) { mode, max in
                model.config.mode = mode
                model.config.max = max
            }
            .environmentObject(context)
            .modifier(host.surroundings())
        }
        .confirmationDialog(
            isScript ? editor.deleteScriptTitle : editor.deleteAutomationTitle,
            isPresented: $confirmsDelete,
            titleVisibility: .visible
        ) {
            Button(editor.delete, role: .destructive) {
                Task {
                    if await model.delete() {
                        dismiss()
                    }
                }
            }
            Button(editor.cancel, role: .cancel) {}
        } message: {
            Text(editor.deleteText(title))
        }
        .confirmationDialog(editor.unsavedTitle, isPresented: $confirmsLeave, titleVisibility: .visible) {
            Button(editor.save) {
                Task {
                    if model.config.alias == nil {
                        naming = .saving
                    } else if await model.save() {
                        dismiss()
                    }
                }
            }
            Button(editor.discard, role: .destructive) {
                dismiss()
            }
            Button(editor.cancel, role: .cancel) {}
        } message: {
            Text(isScript ? editor.unsavedScriptText : editor.unsavedAutomationText)
        }
        .confirmationDialog(
            isScript ? editor.migrateScriptTitle : editor.migrateAutomationTitle,
            isPresented: $confirmsMigrate,
            titleVisibility: .visible
        ) {
            Button(editor.migrate) {
                openCopy(keepingAlias: true)
            }
            Button(editor.cancel, role: .cancel) {}
        } message: {
            Text(isScript ? editor.migrateScriptText : editor.migrateAutomationText)
        }
        .navigationDestination(isPresented: $showsTraces) {
            if let id = model.id {
                DashboardTracePage(host: host, domain: isScript ? .script : .automation, itemId: id)
                    .modifier(host.surroundings())
            }
        }
        .navigationDestination(isPresented: $showsCopy) {
            DashboardConfigEditorView(host: host, kind: kind, source: .new(initial: copy, add: nil))
                .modifier(host.surroundings())
        }
        .task {
            model.isScriptIdTaken = { context.states.entity("script.\($0)") != nil }
            model.entityIdOfStored = { id in
                DashboardTraceChildLink.entityId(
                    domain: kind == .script ? .script : .automation,
                    itemId: id,
                    context: context
                )
            }
            await model.load()
            await DashboardAutomationWordsLoader.load(from: host, config: model.config.value)
        }
    }

    // MARK: Content

    private var content: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
                alerts
                if let description = model.config.description {
                    Text(description)
                        .haFont(.subheadline)
                        .haTextStyle(.secondary)
                }
                if showsYAML {
                    DashboardAutomationYAMLField(label: title, value: yaml, isDisabled: model.isReadOnly)
                } else if model.config.blueprint != nil {
                    blueprint
                } else {
                    lists
                }
            }
            .padding(DesignSystem.Spaces.two)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .scrollDismissesKeyboard(.interactively)
    }

    /// The configuration as "Edit in YAML" shows it: without its id, which is put back on what is
    /// written.
    private var yaml: Binding<HADashboardValue> {
        Binding(
            get: {
                var fields = model.config.fields
                fields["id"] = nil
                return .object(fields)
            },
            set: { newValue in
                var edited = AutomationEditorConfig(kind: kind, value: newValue)
                edited.fields["id"] = model.config.fields["id"]
                edited.migratedDeprecated = model.config.migratedDeprecated
                model.config = edited
            }
        )
    }

    @ViewBuilder
    private var lists: some View {
        ForEach(model.config.lists, id: \.key) { list in
            DashboardAutomationElementList(
                host: host,
                title: header(list.kind),
                help: isScript ? nil : help(list.kind),
                kind: list.kind,
                elements: Binding(
                    get: { model.config[list: list.key] },
                    set: { model.config[list: list.key] = $0 }
                ),
                isReadOnly: model.isReadOnly,
                target: add?.kind == list.kind ? add : nil
            )
        }
        if isScript {
            DashboardScriptFieldsSection(
                fields: Binding(get: { model.config.scriptFields }, set: { model.config.scriptFields = $0 }),
                isReadOnly: model.isReadOnly
            )
        }
    }

    private func header(_ kind: AutomationElementKind) -> String {
        switch kind {
        case .trigger: strings.editor.triggersHeader
        case .condition: "\(strings.editor.conditionsHeader) (\(strings.editor.optional))"
        case .action, .unknown: isScript ? strings.editor.sequenceHeader : strings.editor.actionsHeader
        }
    }

    /// What each of an automation's lists is for; the frontend names whoever is reading.
    private func help(_ kind: AutomationElementKind) -> String? {
        switch kind {
        case .trigger: strings.editor.triggersDescription
        case .condition: strings.editor.conditionsDescription(host.context.hass.user?.name ?? "Alice")
        case .action: strings.editor.actionsDescription
        case .unknown: nil
        }
    }

    /// What an automation or script made from a blueprint edits (`blueprint-generic-editor`): the
    /// blueprint, and its inputs.
    @ViewBuilder
    private var blueprint: some View {
        let editor = strings.editor
        HASectionTitle(editor.blueprintHeader)
        if model.blueprints.isEmpty {
            HAInputHelperText(editor.noBlueprints)
        } else {
            HASelect(
                label: editor.blueprintToUse,
                options: model.blueprints.map { HASelectOption(id: $0.path, title: $0.name) },
                selection: Binding(
                    get: { model.config.blueprint?.path ?? "" },
                    set: { model.config.blueprint = AutomationBlueprintUse(path: $0) }
                )
            )
            .disabled(model.isReadOnly)
        }
        if let blueprint = model.blueprint {
            if blueprint.entries.isEmpty, blueprint.error == nil {
                HAInputHelperText(editor.noInputs)
            }
            DashboardBlueprintInputsForm(
                blueprint: blueprint,
                input: Binding(
                    get: { model.config.blueprint?.input ?? [:] },
                    set: { model.config.blueprint?.input = $0 }
                ),
                isDisabled: model.isReadOnly
            )
        }
    }

    @ViewBuilder
    private var alerts: some View {
        let editor = strings.editor
        if let error = model.error {
            HAAlertView(editor.saveFailed(error.isEmpty ? editor.failed : error), alertType: .error)
        }
        ForEach(model.problems, id: \.self) { problem in
            HAAlertView(problem, alertType: .error)
        }
        if model.config.migratedDeprecated {
            HAAlertView(title: editor.deprecatedTitle, alertType: .warning) {
                Text(editor.deprecatedDescription)
            } action: {
                EmptyView()
            }
        }
        if entity?.state == "unavailable" {
            HAAlertView(isScript ? editor.scriptUnavailable : editor.automationUnavailable, alertType: .error)
        }
        if model.blueprintConfig != nil {
            HAAlertView(alertType: .info) {
                Text(isScript ? editor.scriptConfirmTakeControl : editor.automationConfirmTakeControl)
            } action: {
                HStack {
                    Button(editor.yes) {
                        model.confirmTakeControl()
                    }
                    Button(editor.no) {
                        model.cancelTakeControl()
                    }
                }
            }
        } else if model.isReadOnly {
            HAAlertView(alertType: .warning) {
                Text(isScript ? editor.scriptReadOnly : editor.automationReadOnly)
            } action: {
                Button(editor.migrate) {
                    confirmsMigrate = true
                }
            }
        }
        if !isScript, let entity, entity.state == "off" {
            HAAlertView(alertType: .info) {
                Text(editor.automationDisabled)
            } action: {
                Button(editor.enable) {
                    setEnabled(true)
                }
            }
        }
    }

    // MARK: Menu

    @ViewBuilder
    private var menu: some View {
        let editor = strings.editor
        let entity = entity
        Button {
            if let entity {
                context.perform(.moreInfo(entityId: entity.entityId))
            }
        } label: {
            Label(editor.showInfo, systemSymbol: .infoCircle)
        }
        .disabled(entity == nil)
        Button {
            run()
        } label: {
            Label(isScript ? editor.runScript : editor.runActions, systemSymbol: .play)
        }
        .disabled(entity == nil)
        Button {
            showsTraces = true
        } label: {
            Label(editor.showTrace, systemSymbol: .pointTopleftDownCurvedtoPointBottomrightUp)
        }
        .disabled(model.id == nil)
        Button {
            naming = .renaming
        } label: {
            Label(editor.rename, systemSymbol: .pencil)
        }
        .disabled(model.isReadOnly || showsYAML)
        if model.config.blueprint == nil {
            Button {
                changesMode = true
            } label: {
                Label(editor.changeMode, systemSymbol: .arrowTriangleBranch)
            }
            .disabled(model.isReadOnly || showsYAML)
        }
        Button {
            if model.isReadOnly {
                confirmsMigrate = true
            } else {
                openCopy(keepingAlias: false)
            }
        } label: {
            Label(model.isReadOnly ? editor.migrate : editor.duplicate, systemSymbol: .plusSquareOnSquare)
        }
        .disabled(model.blueprintConfig != nil || (!model.isReadOnly && model.id == nil))
        if model.config.blueprint != nil {
            Button {
                Task { await model.takeControl() }
            } label: {
                Label(editor.takeControl, systemSymbol: .docBadgeGearshape)
            }
            .disabled(model.isReadOnly)
        }
        Button {
            showsYAML.toggle()
        } label: {
            Label(showsYAML ? editor.editUI : editor.editYAML, systemSymbol: .listBullet)
        }
        Divider()
        if !isScript {
            Button {
                setEnabled(entity?.state == "off")
            } label: {
                Label(
                    entity?.state == "off" ? editor.enable : editor.disable,
                    systemSymbol: entity?.state == "off" ? .playCircle : .stopCircle
                )
            }
            .disabled(entity == nil)
        }
        Button(role: .destructive) {
            confirmsDelete = true
        } label: {
            Label(editor.delete, systemSymbol: .trash)
        }
        .disabled(model.id == nil || model.isReadOnly)
    }

    // MARK: Actions

    /// Saves, asking a new one's name first when it has none (`_promptAutomationAlias`).
    private func save() {
        if model.id == nil, model.config.alias == nil {
            naming = .saving
        } else {
            Task { await model.save() }
        }
    }

    private func run() {
        guard let entityId = entity?.entityId else {
            return
        }
        Task {
            await model
                .perform(isScript ? .runScript(entityId: entityId, variables: nil) : .runAutomation(entityId: entityId))
        }
    }

    private func setEnabled(_ isEnabled: Bool) {
        guard let entityId = entity?.entityId else {
            return
        }
        Task {
            await model.perform(.setAutomationEnabled(entityId: entityId, isEnabled: isEnabled))
        }
    }

    private func openCopy(keepingAlias: Bool) {
        copy = model.config.duplicate(keepingAlias: keepingAlias)
        showsCopy = true
    }
}

#Preview {
    NavigationStack {
        DashboardConfigEditorView(
            host: DashboardPanelsPreviewHost(context: DashboardConfigPreviewFixtures.context),
            kind: .automation,
            source: .stored(id: "1700000000001")
        )
    }
    .environmentObject(DashboardConfigPreviewFixtures.context)
}
