import SwiftUI

/// The fields of one record of an object field, taken over with "Save".
struct DashboardObjectSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var data: [String: HADashboardValue]
    private let title: String
    private let fields: [HADashboardFormField]
    private let words: DashboardFrontendWords
    private let label: (HADashboardFormField) -> String
    private let localize: (String) -> String?
    private let onSave: ([String: HADashboardValue]) -> Void

    init(
        title: String,
        fields: [HADashboardFormField],
        data: [String: HADashboardValue],
        words: DashboardFrontendWords,
        label: @escaping (HADashboardFormField) -> String,
        localize: @escaping (String) -> String?,
        onSave: @escaping ([String: HADashboardValue]) -> Void
    ) {
        self.title = title
        self.fields = fields
        _data = State(initialValue: data)
        self.words = words
        self.label = label
        self.localize = localize
        self.onSave = onSave
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                DashboardFormView(
                    fields: fields,
                    data: $data,
                    label: { field, _ in label(field) },
                    localize: localize
                )
                .padding(DesignSystem.Spaces.two)
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(words.text("ui.common.cancel")) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(words.text("ui.common.save")) {
                        onSave(data)
                        dismiss()
                    }
                    .disabled(!HADashboardFormField.missingRequired(fields, in: data).isEmpty)
                }
            }
        }
        .haSystemText()
    }
}

#Preview {
    DashboardObjectSheet(
        title: "Segments",
        fields: HADashboardFormField.fields([["name": "from", "selector": ["number": ["mode": "box"]]]]),
        data: ["from": 10],
        words: .english,
        label: { $0.name },
        localize: { _ in nil },
        onSave: { _ in }
    )
    .environmentObject(DashboardPreviewFixtures.context)
}
