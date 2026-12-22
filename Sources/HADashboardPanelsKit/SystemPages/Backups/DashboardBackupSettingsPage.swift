import HADashboardUIKit
import SwiftUI

/// The automatic backups' settings (`ha-config-backup-settings`), under the system's bar: when a
/// backup is made and how many are kept, what it holds, where it is kept, and the encryption
/// key, shown only when asked for. A change is saved a moment after it is made, as the frontend
/// saves it.
public struct DashboardBackupSettingsPage<Host: DashboardSystemPagesHost>: View {
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @Environment(\.dashboardSystemPagesStrings) private var pagesStrings
    @Environment(\.locale) private var locale
    @ObservedObject private var host: Host
    @State private var state = DashboardSystemLoadState<BackupSettings>.loading
    @State private var draft = BackupSettings()
    @State private var agents: [BackupAgent] = []
    /// Whether the custom retention is being set, which a retention of three backups alone does
    /// not say.
    @State private var isCustomRetention = false
    @State private var isShowingKey = false
    @State private var failure: String?
    /// Whether the server runs a Supervisor: folders, apps and app-update backups only exist with one.
    @State private var hasSupervisor = false

    public init(host: Host) {
        self.host = host
    }

    private var strings: SystemPagesBackupStrings {
        pagesStrings.backup
    }

    public var body: some View {
        Group {
            switch state {
            case .loaded:
                list
            case .loading:
                DashboardSystemLoadingView(failure: nil)
            case let .failed(message):
                DashboardSystemLoadingView(failure: .some(message))
            }
        }
        .navigationTitle(strings.settingsTitle)
        .navigationBarTitleDisplayMode(.large)
        .systemPagesFailureAlert($failure)
        .task {
            await load()
        }
        .task(id: draft) {
            // Saved once the changes pause, as the frontend's debounced save.
            guard let saved = state.value, saved != draft else {
                return
            }
            try? await Task.sleep(for: .milliseconds(500))
            guard !Task.isCancelled else {
                return
            }
            await save()
        }
    }

    private var list: some View {
        List {
            cycle
            DashboardBackupDataSection(
                includeHomeAssistant: nil,
                includeDatabase: $draft.includeDatabase,
                includeFolders: $draft.includeFolders,
                includeAllAddons: $draft.includeAllAddons,
                hasSupervisor: hasSupervisor
            )
            locations
            if let key = draft.password, !key.isEmpty {
                encryptionKey(key)
            }
        }
        .listStyle(.insetGrouped)
    }

    // MARK: Backup cycle (`ha-backup-config-schedule`, `ha-backup-config-retention`)

    private var cycle: some View {
        Section {
            Picker(selection: Binding(get: { draft.recurrence }, set: { draft.setRecurrence($0) })) {
                Text(strings.optionNever).tag(BackupScheduleRecurrence.never)
                Text(strings.optionDaily).tag(BackupScheduleRecurrence.daily)
                Text(strings.optionCustomDays).tag(BackupScheduleRecurrence.customDays)
            } label: {
                label(strings.schedule, strings.scheduleDescription)
            }
            if draft.recurrence == .customDays {
                VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
                    Text(strings.backupEvery)
                    HStack(spacing: DesignSystem.Spaces.half) {
                        ForEach(BackupDay.allCases.filter { $0 != .unknown }, id: \.self) { day in
                            Button(strings.shortWeekdays[day.rawValue] ?? day.rawValue) {
                                draft.toggle(day)
                            }
                            .buttonStyle(.bordered)
                            .tint(draft.days.contains(day) ? Color.haPrimary : Color(uiColor: .secondaryLabel))
                        }
                    }
                }
            }
            if draft.recurrence != .never {
                let range = DashboardBackupSchedule.optimalRange(locale: locale)
                Picker(selection: Binding(get: { draft.time != nil }, set: { isCustom in
                    draft.time = isCustom ? "04:45:00" : nil
                })) {
                    Text(strings.timeDefault).tag(false)
                    Text(strings.custom).tag(true)
                } label: {
                    label(strings.time, strings.timeDescription(range.start, range.end))
                }
                if let time = DashboardBackupSchedule.date(draft.time) {
                    DatePicker(
                        strings.customTimeLabel,
                        selection: Binding(get: { time }, set: { draft.time = DashboardBackupSchedule.time(of: $0) }),
                        displayedComponents: .hourAndMinute
                    )
                }
            }
            Picker(selection: Binding(
                get: { isCustomRetention ? .custom : DashboardBackupRetentionPreset(draft.retention) },
                set: { preset in
                    isCustomRetention = preset == .custom
                    draft.retention = preset.retention(from: draft.retention)
                }
            )) {
                Text(strings.retentionThree).tag(DashboardBackupRetentionPreset.threeCopies)
                Text(strings.retentionForever).tag(DashboardBackupRetentionPreset.forever)
                Text(strings.custom).tag(DashboardBackupRetentionPreset.custom)
            } label: {
                label(strings.retention, strings.retentionDescription)
            }
            if isCustomRetention || DashboardBackupRetentionPreset(draft.retention) == .custom {
                customRetention
            }
        } header: {
            Text(strings.cycleTitle)
        } footer: {
            Text(strings.cycleDescription)
        }
    }

    /// "Keep only <n> backups | days".
    private var customRetention: some View {
        let countsDays = draft.retention.days != nil
        let value = draft.retention.days ?? draft.retention.copies ?? 3
        return HStack {
            Stepper(
                "\(strings.keepOnly) \(value)",
                value: Binding(get: { value }, set: { new in
                    draft.retention = countsDays ? BackupRetention(days: new) : BackupRetention(copies: new)
                }),
                in: 1 ... 9999
            )
            Picker(strings.retention, selection: Binding(get: { countsDays }, set: { days in
                draft.retention = days ? BackupRetention(days: value) : BackupRetention(copies: value)
            })) {
                Text(strings.unitBackups).tag(false)
                Text(strings.unitDays).tag(true)
            }
            .labelsHidden()
        }
    }

    // MARK: Locations (`ha-backup-config-agents`)

    private var locations: some View {
        Section {
            ForEach(agents) { agent in
                Toggle(isOn: Binding(get: { draft.agentIds.contains(agent.id) }, set: { isOn in
                    draft.agentIds.removeAll { $0 == agent.id }
                    if isOn {
                        draft.agentIds.append(agent.id)
                    }
                })) {
                    Label {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(DashboardBackupSupport.name(of: agent.id, among: agents, host: host, strings: strings))
                            if draft.unprotectedAgentIds.contains(agent.id) {
                                Text(strings.encryptionTurnedOff)
                                    .font(.footnote)
                                    .foregroundStyle(Color.haWarningColor)
                            } else if BackupAgent.isNetworkMount(agent.id) {
                                Text(strings.networkStorage)
                                    .font(.footnote)
                                    .foregroundStyle(Color(uiColor: .secondaryLabel))
                            }
                        }
                    } icon: {
                        MaterialDesignIconsImage(icon: DashboardBackupSupport.icon(of: agent.id), size: 24)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            ForEach(agents) { agent in
                NavigationLink {
                    DashboardBackupLocationPage(host: host, agentId: agent.id)
                        .modifier(host.surroundings())
                } label: {
                    let name = DashboardBackupSupport.name(of: agent.id, among: agents, host: host, strings: strings)
                    Text("\(strings.locationTitle): \(name)")
                }
            }
            if agents.isEmpty {
                Text(strings.locationsNone)
                    .foregroundStyle(Color(uiColor: .secondaryLabel))
            } else if draft.agentIds.isEmpty {
                HAAlertView(title: strings.noLocation, alertType: .warning) {
                    Text(strings.noLocationDescription)
                }
                .listRowInsets(EdgeInsets())
            }
        } header: {
            Text(strings.locations)
        } footer: {
            Text(strings.settingsLocationsDescription)
        }
        .toggleStyle(.haSwitch)
    }

    // MARK: Encryption key (`ha-backup-config-encryption-key`, `dialog-show-backup-encryption-key`)

    private func encryptionKey(_ key: String) -> some View {
        Section {
            if isShowingKey {
                Text(key)
                    .font(.body.monospaced())
                    .textSelection(.enabled)
                Button(strings.copy) {
                    UIPasteboard.general.string = key
                }
            }
            Button {
                isShowingKey.toggle()
            } label: {
                HStack {
                    label(strings.showKey, strings.showKeyDescription)
                    Spacer(minLength: 8)
                    Text(isShowingKey ? strings.hide : strings.show)
                }
            }
            .tint(Color(uiColor: .label))
        } header: {
            Text(strings.encryptionKey)
        } footer: {
            Text(strings.encryptionKeyDescription)
        }
    }

    private func label(_ title: String, _ description: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
            Text(description)
                .font(.footnote)
                .foregroundStyle(Color(uiColor: .secondaryLabel))
        }
    }

    private func load() async {
        hasSupervisor = await SystemPagesComponents.hasSupervisor(host)
        switch await host.systemPages(.backupConfig) {
        case let .success(value):
            let settings = BackupSettings(value: value)
            draft = settings
            state = .loaded(settings)
        case let .failure(error):
            state = .failed(error.message)
        }
        if case let .success(value) = await host.systemPages(.backupAgents) {
            agents = BackupAgent.list(value: value)
        }
    }

    /// `saveBackupConfig`; what the server refuses is said, and the settings go back to what it holds.
    private func save() async {
        let sent = draft
        switch await host.systemPages(.updateBackupConfig(sent.update)) {
        case .success:
            state = .loaded(sent)
        case let .failure(error):
            failure = error.message ?? panelStrings.errorLabel
            if let saved = state.value {
                draft = saved
            }
        }
    }
}

#Preview {
    NavigationStack {
        DashboardBackupSettingsPage(host: DashboardSystemPagesPreviewHost())
    }
}
