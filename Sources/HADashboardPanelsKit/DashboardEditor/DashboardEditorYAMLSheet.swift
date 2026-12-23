import HADashboardRuntimeKit
import HADashboardUIKit
import SwiftUI

/// The configuration of a card, a badge or a section as YAML, with how it will look over it: the "Edit
/// in YAML" of `hui-dialog-edit-card`, `hui-dialog-edit-badge` and `hui-dialog-edit-section`.
struct DashboardEditorYAMLSheet: View {
    @EnvironmentObject private var model: DashboardEditorModel
    @Environment(\.dismiss) private var dismiss
    @State private var text: String

    private let item: DashboardEditorItem
    private let original: String

    init(item: DashboardEditorItem) {
        let original = item.value.map(AutomationYAML.string(from:)) ?? ""
        self.item = item
        self.original = original
        _text = State(initialValue: original)
    }

    var body: some View {
        let result = DashboardEditorYAML.result(of: text, kind: item.kind)
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: DesignSystem.Spaces.three) {
                    if case let .success(value) = result, item.kind != .section {
                        preview(value)
                    }
                    VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
                        HATextArea(
                            label: model.strings.configuration,
                            text: $text,
                            placeholder: "type: tile\nentity: light.living_room"
                        )
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                        if case let .failure(problem) = result, !text.isEmpty {
                            HAInputHelperText(message(problem), isError: true)
                        }
                    }
                    if item.isNew, let copied = model.clipboard[item.kind] {
                        Button(model.strings.pasteFromClipboard) {
                            text = AutomationYAML.string(from: copied)
                        }
                        .buttonStyle(.secondaryButton)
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
                        guard case let .success(value) = result else {
                            return
                        }
                        model.save(value, as: item)
                        dismiss()
                    }
                    .disabled(!isChanged || (try? result.get()) == nil)
                }
            }
        }
    }

    private var isChanged: Bool {
        text != original
    }

    private var title: String {
        switch item.kind {
        case .badge: item.isNew ? model.strings.addBadge : model.strings.editBadge
        case .section: model.strings.sectionSettings
        case .card, .view: item.isNew ? model.strings.addCard : model.strings.editCard
        }
    }

    private func preview(_ value: HADashboardValue) -> some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
            Text(model.strings.preview)
                .haFont(.subheadline)
                .haTextStyle(.secondary)
            if item.kind == .badge {
                DashboardBadgePreview(badge: HADashboardParser.badge(from: value))
            } else {
                DashboardCardPreview(card: HADashboardParser.card(from: value))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .allowsHitTesting(false)
    }

    private func message(_ problem: DashboardEditorYAMLProblem) -> String {
        switch problem {
        case .invalid: model.strings.invalidYAML
        case .missingType: model.strings.typeRequired
        }
    }
}

#Preview {
    DashboardEditorYAMLSheet(item: DashboardEditorItem(
        kind: .card,
        path: DashboardConfigPath(string: "views/0/sections/0/cards/1"),
        isNew: false,
        value: ["type": "tile", "entity": "light.ceiling"]
    ))
    .dashboardEditorPreview()
}
