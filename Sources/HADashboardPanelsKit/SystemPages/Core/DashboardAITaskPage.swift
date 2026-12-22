import HADashboardUIKit
import SwiftUI

/// The AI page of Home Assistant's settings (`ha-config-section-ai` with its `ai-task-pref`),
/// under the system's bar: which AI task entity suggests names, which generates images and which
/// decides, each picked among the entities that can, and saved with the bar's button.
public struct DashboardAITaskPage<Host: DashboardSystemPagesHost>: View {
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @Environment(\.dashboardSystemPagesStrings) private var pagesStrings
    @ObservedObject private var host: Host
    @State private var state = DashboardSystemLoadState<AITaskPreferences>.loading
    @State private var draft = AITaskPreferences()
    @State private var isSaving = false
    @State private var failure: String?

    public init(host: Host) {
        self.host = host
    }

    private var strings: SystemPagesCoreStrings {
        pagesStrings.core
    }

    public var body: some View {
        Group {
            switch state {
            case let .loaded(saved):
                list(saved)
            case .loading:
                DashboardSystemLoadingView(failure: nil)
            case let .failed(message):
                DashboardSystemLoadingView(failure: .some(message))
            }
        }
        .navigationTitle(strings.aiTitle)
        .navigationBarTitleDisplayMode(.large)
        .systemPagesFailureAlert($failure)
        .task {
            await load()
        }
    }

    private func list(_ saved: AITaskPreferences) -> some View {
        List {
            Section {
                picker(.genData, strings.aiGenDataHeader, strings.aiGenDataDescription)
                picker(.genImage, strings.aiGenImageHeader, strings.aiGenImageDescription)
                picker(.evaluate, strings.aiEvaluateHeader, strings.aiEvaluateDescription)
            } header: {
                Text(strings.aiTaskHeader)
            } footer: {
                Text(strings.aiTaskDescription)
            }
        }
        .listStyle(.insetGrouped)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button(strings.save) {
                    Task {
                        await save(from: saved)
                    }
                }
                .disabled(isSaving || draft == saved)
            }
        }
    }

    private func picker(_ task: AITaskPreference, _ title: String, _ description: String) -> some View {
        Picker(selection: Binding(get: { draft[task] }, set: { draft[task] = $0 })) {
            Text(strings.aiNone).tag(String?.none)
            ForEach(entities(for: task), id: \.self) { entityId in
                Text(host.context.presenter.name(entityId: entityId, entity: host.context.states.entity(entityId)))
                    .tag(String?.some(entityId))
            }
        } label: {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                Text(description)
                    .font(.footnote)
                    .foregroundStyle(Color(uiColor: .secondaryLabel))
            }
        }
    }

    /// The `ai_task` entities that can do a task, and the one picked even when it no longer can.
    private func entities(for task: AITaskPreference) -> [String] {
        var ids = host.context.states.all.filter { entity in
            let features = entity.attributes.dictionary["supported_features"] as? Int ?? 0
            return task.offers(entityId: entity.entityId, supportedFeatures: features)
        }
        .map(\.entityId)
        .sorted()
        if let picked = draft[task], !ids.contains(picked) {
            ids.insert(picked, at: 0)
        }
        return ids
    }

    private func load() async {
        switch await host.systemPages(.aiTaskPreferences) {
        case let .success(value):
            let preferences = AITaskPreferences(value: value)
            draft = preferences
            state = .loaded(preferences)
        case let .failure(error):
            state = .failed(error.message)
        }
    }

    /// `saveAITaskPreferences`: only the tasks that changed.
    private func save(from saved: AITaskPreferences) async {
        var update = AITaskPreferencesUpdate()
        for task in AITaskPreference.allCases where draft[task] != saved[task] {
            update.entities[task] = draft[task]
        }
        guard !update.isEmpty else {
            return
        }
        isSaving = true
        defer { isSaving = false }
        switch await host.systemPages(.setAITaskPreferences(update)) {
        case let .success(value):
            let preferences = value.objectValue == nil ? draft : AITaskPreferences(value: value)
            draft = preferences
            state = .loaded(preferences)
        case let .failure(error):
            failure = error.message ?? panelStrings.errorLabel
        }
    }
}

#Preview {
    NavigationStack {
        DashboardAITaskPage(host: DashboardSystemPagesPreviewHost())
    }
}
