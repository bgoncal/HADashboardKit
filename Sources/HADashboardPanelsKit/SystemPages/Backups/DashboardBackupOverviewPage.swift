import HADashboardUIKit
import SwiftUI

/// The backups' overview (`ha-config-backup-overview`), under the system's bar: how the automatic
/// backups went and when the next one is, what the manager is doing while it works, how many
/// backups there are with the way to all of them, the automatic backups' settings in a few lines
/// with the way to change them, and the bar's button to back up now, automatically or by hand.
public struct DashboardBackupOverviewPage<Host: DashboardSystemPagesHost>: View {
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @Environment(\.dashboardSystemPagesStrings) private var pagesStrings
    @Environment(\.locale) private var locale
    @Environment(\.dashboardPanelNow) private var now
    @ObservedObject private var host: Host
    @State private var state = DashboardSystemLoadState<BackupOverview>.loading
    @State private var settings: BackupSettings?
    @State private var agents: [BackupAgent] = []
    @State private var isAskingHowToBackUp = false
    @State private var isChoosingManualBackup = false
    @State private var isCreating = false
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
            case let .loaded(overview):
                list(overview)
            case .loading:
                DashboardSystemLoadingView(failure: nil)
            case let .failed(message):
                DashboardSystemLoadingView(failure: .some(message))
            }
        }
        .navigationTitle(strings.title)
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    isAskingHowToBackUp = true
                } label: {
                    if isCreating {
                        ProgressView()
                    } else {
                        Label(strings.backupNow, systemSymbol: .plus)
                    }
                }
                .disabled(isCreating || state.value.map { $0.state != .idle } ?? true)
                // `dialog-new-backup`: automatic needs the encryption key the settings hold.
                .confirmationDialog(strings.backupNow, isPresented: $isAskingHowToBackUp, titleVisibility: .visible) {
                    if settings?.password?.isEmpty == false {
                        Button(strings.newAutomatic) {
                            Task {
                                await create(.generateAutomaticBackup)
                            }
                        }
                    }
                    Button(strings.newManual) {
                        isChoosingManualBackup = true
                    }
                    Button(panelStrings.cancelLabel, role: .cancel) {}
                } message: {
                    Text(
                        settings?.password?.isEmpty == false
                            ? "\(strings.newAutomaticDescription)\n\(strings.newManualDescription)"
                            : strings.newManualDescription
                    )
                }
            }
        }
        .sheet(isPresented: $isChoosingManualBackup) {
            NavigationStack {
                DashboardBackupGenerateView(
                    host: host,
                    agents: agents,
                    password: settings?.password,
                    hasSupervisor: hasSupervisor
                ) { parameters in
                    Task {
                        await create(.generateBackup(parameters))
                    }
                }
            }
            .modifier(host.surroundings())
        }
        .systemPagesFailureAlert($failure)
        .task {
            await load()
            // The manager says what it does as it does it: the page reads again when it is done.
            for await event in host.systemPagesEvents(.backupEvents) {
                await follow(event)
            }
        }
    }

    private var reference: Date {
        now ?? Date()
    }

    private func relative(_ date: Date) -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.locale = locale
        return formatter.localizedString(for: date, relativeTo: reference)
    }

    private func list(_ overview: BackupOverview) -> some View {
        List {
            Section {
                if overview.state != .idle {
                    Label {
                        Text(progressHeading(overview.state))
                            .font(.headline)
                    } icon: {
                        ProgressView()
                    }
                }
                summary(overview)
            }
            Section(strings.myBackups) {
                ForEach(countedTypes, id: \.self) { type in
                    let counted = overview.summary(of: type, hasSupervisor: hasSupervisor)
                    LabeledContent(
                        count(counted.count, of: type),
                        value: strings.totalSize(DashboardBackupSupport.size(counted.size, locale: locale))
                    )
                }
                NavigationLink(strings.showAll) {
                    DashboardBackupsListPage(host: host)
                        .modifier(host.surroundings())
                }
            }
            if let settings {
                Section(strings.automaticBackup) {
                    settingsRow(.calendarSyncIcon, strings.settingsSchedule, scheduleDescription(settings))
                    settingsRow(
                        .databaseIcon,
                        strings.settingsData,
                        settings.includeDatabase ? strings.dataSettingsHistory : strings.dataSettingsOnly
                    )
                    settingsRow(.uploadIcon, strings.settingsLocations, locationsDescription(settings))
                    NavigationLink(strings.configure) {
                        DashboardBackupSettingsPage(host: host)
                            .modifier(host.surroundings())
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .refreshable {
            await load()
        }
    }

    /// `ha-backup-overview-backups`: automatic, app update (with a Supervisor), manual.
    private var countedTypes: [BackupType] {
        hasSupervisor ? [.automatic, .appUpdate, .manual] : [.automatic, .manual]
    }

    private func count(_ count: Int, of type: BackupType) -> String {
        switch type {
        case .automatic: strings.countAutomatic(count)
        case .appUpdate: strings.countAppUpdate(count)
        case .manual, .unknown: strings.countManual(count)
        }
    }

    private func progressHeading(_ state: BackupManagerState) -> String {
        switch state {
        case .restoreBackup: strings.progressRestoring
        case .receiveBackup: strings.progressReceiving
        default: strings.progressCreating
        }
    }

    /// `ha-backup-overview-summary`: how the automatic backups went, and when the next one is.
    private func summary(_ overview: BackupOverview) -> some View {
        let last = overview.lastAutomaticBackup
        let (icon, color, heading, description): (MaterialDesignIcons, Color, String, String) =
            if overview.lastAutomaticBackupFailed, let attempted = overview.lastAttemptedAutomaticBackup {
                (
                    .alertIcon,
                    .haErrorColor,
                    strings.summaryFailed,
                    strings.summaryFailedDescription(relative(attempted))
                )
            } else if let last {
                (
                    .checkIcon,
                    .haSuccessColor,
                    strings.summarySuccess,
                    strings.summaryLastSuccessful(relative(last.date), last.agents.filter(\.succeeded).count)
                )
            } else {
                (.alertIcon, .haWarningColor, strings.summaryNoBackup, strings.summaryNoBackupDescription)
            }
        return VStack(alignment: .leading, spacing: 12) {
            Label {
                VStack(alignment: .leading, spacing: 2) {
                    Text(heading)
                        .font(.headline)
                    Text(description)
                        .font(.subheadline)
                        .foregroundStyle(Color(uiColor: .secondaryLabel))
                        .fixedSize(horizontal: false, vertical: true)
                }
            } icon: {
                MaterialDesignIconsImage(icon: icon, size: 24)
                    .foregroundStyle(color)
            }
            Label {
                Text(nextBackup(overview))
                    .font(.subheadline)
            } icon: {
                MaterialDesignIconsImage(icon: .calendarSyncIcon, size: 24)
                    .foregroundStyle(Color(uiColor: .secondaryLabel))
            }
        }
        .padding(.vertical, 4)
    }

    private func nextBackup(_ overview: BackupOverview) -> String {
        guard let next = overview.nextAutomaticBackup else {
            return strings.summaryNoAutomatic
        }
        let calendar = Calendar.current
        let day = if calendar.isDate(next, inSameDayAs: reference) {
            strings.today
        } else if let tomorrow = calendar.date(byAdding: .day, value: 1, to: reference),
                  calendar.isDate(next, inSameDayAs: tomorrow) {
            strings.tomorrow
        } else {
            next.formatted(Date.FormatStyle(date: .abbreviated, time: .omitted).locale(locale))
        }
        let time = next.formatted(Date.FormatStyle(date: .omitted, time: .shortened).locale(locale))
        return strings.summaryNext(day, time)
    }

    private func settingsRow(_ icon: MaterialDesignIcons, _ title: String, _ description: String) -> some View {
        Label {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                Text(description)
                    .font(.footnote)
                    .foregroundStyle(Color(uiColor: .secondaryLabel))
            }
        } icon: {
            MaterialDesignIconsImage(icon: icon, size: 24)
                .foregroundStyle(Color(uiColor: .secondaryLabel))
        }
    }

    /// `ha-backup-overview-settings`' schedule line: when, and how many are kept.
    private func scheduleDescription(_ settings: BackupSettings) -> String {
        let time = DashboardBackupSchedule.time(settings.time, locale: locale)
        let when: String
        switch settings.recurrence {
        case .never, .unknown:
            return strings.scheduleNever
        case .daily:
            when = strings.scheduleDaily(time)
        case .customDays:
            let days = settings.days.compactMap { strings.shortWeekdays[$0.rawValue] }
                .formatted(.list(type: .and).locale(locale))
            when = strings.scheduleDays(days, time)
        }
        let kept = if let copies = settings.retention.copies {
            strings.keepBackups(copies)
        } else if let days = settings.retention.days {
            strings.keepDays(days)
        } else {
            strings.keepAll
        }
        return "\(when) \(kept)"
    }

    /// `ha-backup-overview-settings`' locations line.
    private func locationsDescription(_ settings: BackupSettings) -> String {
        let known = settings.agentIds.filter { id in agents.contains { $0.id == id } }
        let offSite = known.filter { !BackupAgent.isLocal($0) }
        if known.isEmpty {
            return strings.locationsNone
        }
        if offSite.isEmpty {
            return strings.locationsLocalOnly
        }
        if offSite.count == 1, let only = offSite.first {
            let name = DashboardBackupSupport.name(of: only, among: agents, host: host, strings: strings)
            return strings.locationsOne(name)
        }
        return strings.locationsMany(offSite.count)
    }

    private func load() async {
        hasSupervisor = await SystemPagesComponents.hasSupervisor(host)
        switch await host.systemPages(.backupInfo) {
        case let .success(value):
            state = .loaded(BackupOverview(value: value))
        case let .failure(error):
            if state.value == nil {
                state = .failed(error.message)
            }
        }
        if case let .success(value) = await host.systemPages(.backupConfig) {
            settings = BackupSettings(value: value)
        }
        if case let .success(value) = await host.systemPages(.backupAgents) {
            agents = BackupAgent.list(value: value)
        }
    }

    /// A manager event: the state it is in is shown at once, and the backups are read again when
    /// it is idle again. An agent's upload progress (it names an `agent_id`) changes nothing here.
    private func follow(_ event: HADashboardValue) async {
        guard let event = BackupManagerEvent(value: event), var overview = state.value else {
            return
        }
        if event.managerState == .idle {
            await load()
        } else if overview.state != event.managerState {
            overview.state = event.managerState
            state = .loaded(overview)
        }
    }

    /// `_newBackup`: asks for the backup, says why when the server refuses, reads the list again.
    private func create(_ request: SystemPagesServerRequest) async {
        isCreating = true
        defer { isCreating = false }
        if case let .failure(error) = await host.systemPages(request) {
            failure = [strings.createFailed, error.message].compactMap { $0 }.joined(separator: "\n")
        }
        await load()
    }
}

#Preview {
    NavigationStack {
        DashboardBackupOverviewPage(host: DashboardSystemPagesPreviewHost())
    }
    .environment(\.dashboardPanelNow, DashboardSystemPreviewServer.now)
}
