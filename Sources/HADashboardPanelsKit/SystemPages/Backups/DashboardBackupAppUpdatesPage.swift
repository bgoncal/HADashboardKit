import HADashboardUIKit
import SwiftUI

/// What is backed up before an app's update (`ha-config-backup-app-update-backups`), under the
/// system's bar: whether it is, and how many of those backups are kept. A change is saved a
/// moment after it is made.
public struct DashboardBackupAppUpdatesPage<Host: DashboardSystemPagesHost>: View {
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @Environment(\.dashboardSystemPagesStrings) private var pagesStrings
    @ObservedObject private var host: Host
    /// What the server holds; `nil` until it is read.
    @State private var saved: SupervisorUpdateSettings?
    @State private var draft = SupervisorUpdateSettings()
    @State private var error: String?

    public init(host: Host) {
        self.host = host
    }

    private var strings: SystemPagesBackupStrings {
        pagesStrings.backup
    }

    public var body: some View {
        HAInsetList {
            if let error {
                HAAlertView(error, alertType: .error)
                    .listRowInsets(EdgeInsets())
            }
            if saved != nil {
                Section {
                    Picker(selection: $draft.backsUpApps) {
                        Text(strings.updateSkip).tag(false)
                        Text(strings.updateBackUp).tag(true)
                    } label: {
                        DashboardBackupLabel(strings.updatePreference, strings.updatePreferenceDescription)
                    }
                    if draft.backsUpApps {
                        Stepper(value: $draft.appBackupCopies, in: 1 ... 9999) {
                            DashboardBackupLabel(
                                "\(strings.retention): \(draft.appBackupCopies) \(strings.unitBackups)",
                                strings.appUpdateRetentionDescription
                            )
                        }
                    }
                } header: {
                    Text("\(strings.appUpdateBackupsDescription)\n\n\(strings.appUpdateLocalOnly)")
                        .haFont(.subheadline)
                        .textCase(nil)
                }
            }
        }
        .overlay {
            if saved == nil, error == nil {
                ProgressView()
            }
        }
        .navigationTitle(strings.appUpdateBackups)
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await load()
        }
        .task(id: draft) {
            guard let saved, saved != draft else {
                return
            }
            try? await Task.sleep(for: .milliseconds(500))
            guard !Task.isCancelled else {
                return
            }
            await save(draft)
        }
        .onDisappear {
            // Leaving before the pause is over keeps the change, as the frontend's debounce does.
            guard let saved, saved != draft else {
                return
            }
            let sent = draft
            Task {
                await save(sent)
            }
        }
    }

    private func load() async {
        switch await host.systemPages(.supervisorUpdateConfig) {
        case let .success(value):
            let settings = SupervisorUpdateSettings(value: value)
            draft = settings
            saved = settings
        case let .failure(failure):
            error = strings.appUpdateLoadError(failure.message ?? panelStrings.errorLabel)
        }
    }

    private func save(_ sent: SupervisorUpdateSettings) async {
        error = nil
        switch await host.systemPages(.setSupervisorUpdateConfig(sent)) {
        case .success:
            saved = sent
        case let .failure(failure):
            error = strings.appUpdateSaveError(failure.message ?? panelStrings.errorLabel)
        }
    }
}

#Preview {
    NavigationStack {
        DashboardBackupAppUpdatesPage(host: DashboardSystemPagesPreviewHost())
    }
}
