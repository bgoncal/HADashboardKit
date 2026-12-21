import HADashboardUIKit
import SwiftUI

/// The developer tools' actions (`tools-action`), drawn the way the app's settings are, in the
/// frontend's YAML mode: the action picked from the server's, what it is performed with in YAML,
/// the fields it takes, and what it answered.
public struct DashboardActionsToolPage<Host: DashboardPanelsHost>: View {
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @ObservedObject private var host: Host
    @State private var actions: [ServerAction] = []
    @State private var yaml: String
    @State private var isPicking = false
    @State private var isPerforming = false
    @State private var response: HADashboardValue?
    @State private var error: String?

    /// - Parameter yaml: what the editor holds on opening, in the frontend's YAML mode
    ///   (`action:`, `target:`, `data:`).
    public init(host: Host, yaml: String = "action: \"\"\ndata: {}") {
        self.host = host
        self._yaml = State(initialValue: yaml)
    }

    private var strings: DashboardSystemStrings {
        panelStrings.system
    }

    /// The action the editor names, among the server's.
    private var selected: ServerAction? {
        guard let id = (try? HADashboardValue(yaml: yaml))?["action"]?.stringValue else {
            return nil
        }
        return actions.first { $0.id == id }
    }

    public var body: some View {
        List {
            Section {
                Button {
                    isPicking = true
                } label: {
                    LabeledContent(strings.actionsAction) {
                        Text(selected.map { $0.name ?? $0.id } ?? "—")
                    }
                }
                .tint(Color(uiColor: .label))
                VStack(alignment: .leading, spacing: 4) {
                    Text(strings.actionsData)
                        .font(.footnote)
                        .foregroundStyle(Color(uiColor: .secondaryLabel))
                    TextEditor(text: $yaml)
                        .font(.footnote.monospaced())
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                        .frame(minHeight: 120)
                }
                Button {
                    Task {
                        await perform()
                    }
                } label: {
                    HStack {
                        Text(strings.actionsPerform)
                        if isPerforming {
                            Spacer()
                            ProgressView()
                        }
                    }
                }
                .disabled(selected == nil || isPerforming)
            } header: {
                Text(strings.toolsActions)
            } footer: {
                if let error {
                    Text(error)
                        .foregroundStyle(Color.haErrorColor)
                } else {
                    Text(selected?.description ?? strings.actionsDescription)
                }
            }
            if let response {
                Section(strings.actionsResponse) {
                    Text(response.displayText)
                        .font(.footnote.monospaced())
                        .textSelection(.enabled)
                }
            }
            if let selected, !selected.fields.isEmpty || selected.acceptsTarget {
                Section {
                    ForEach(selected.fields) { field in
                        VStack(alignment: .leading, spacing: 2) {
                            Text(field.isRequired ? "\(field.key) *" : field.key)
                                .font(.subheadline.monospaced())
                            if let description = field.description {
                                Text(description)
                                    .font(.footnote)
                                    .foregroundStyle(Color(uiColor: .secondaryLabel))
                            }
                            if let example = field.example {
                                Text(example)
                                    .font(.footnote.monospaced())
                                    .foregroundStyle(Color(uiColor: .tertiaryLabel))
                            }
                        }
                    }
                } footer: {
                    if selected.acceptsTarget {
                        Text(strings.actionsAcceptsTarget)
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle(strings.toolsActions)
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $isPicking) {
            DashboardActionPicker(actions: actions) { action in
                yaml = action.yamlTemplate
                response = nil
                error = nil
                isPicking = false
            }
        }
        .task {
            if case let .success(value) = await host.system(.actions) {
                actions = ServerAction.actions(in: value)
            }
        }
    }

    /// `execute_script` with what the editor holds, asking for the answer of an action that gives
    /// one.
    private func perform() async {
        guard let action = selected else {
            return
        }
        let value: HADashboardValue
        do {
            value = try HADashboardValue(yaml: yaml)
        } catch {
            self.error = strings.actionsInvalidYAML
            return
        }
        error = nil
        isPerforming = true
        defer { isPerforming = false }
        let result = await host.system(.performAction(
            domain: action.domain,
            service: action.service,
            data: value["data"] ?? [:],
            target: value["target"],
            returnsResponse: action.returnsResponse
        ))
        switch result {
        case let .success(answer):
            response = action.returnsResponse ? answer["response"] ?? .null : nil
        case let .failure(failure):
            error = failure.message ?? panelStrings.errorLabel
        }
    }
}

#Preview {
    NavigationStack {
        DashboardActionsToolPage(host: DashboardPanelsPreviewHost())
    }
}
