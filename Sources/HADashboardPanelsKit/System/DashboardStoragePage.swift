import HADashboardUIKit
import SwiftUI

/// The storage page of Home Assistant's settings (`ha-config-section-storage`), drawn the way the
/// app's settings are: how full the disk is and how worn the drive, on a server that runs a
/// Supervisor, and which entities take the most room in the database, worked out when asked.
public struct DashboardStoragePage<Host: DashboardPanelsHost>: View {
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @Environment(\.locale) private var locale
    @Environment(\.dashboardPanelNow) private var now
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var host: Host
    @State private var storage: StorageInfo?
    @State private var hasLoadedStorage = false
    @State private var database: DatabaseUsage?
    @State private var isCalculating = false

    /// How many of the entities that take the most room are listed.
    private static var listedEntities: Int {
        10
    }

    public init(host: Host) {
        self.host = host
    }

    private var strings: DashboardSystemStrings {
        panelStrings.system
    }

    public var body: some View {
        List {
            Section(strings.storageUsedSpace) {
                if let storage {
                    disk(storage)
                } else if hasLoadedStorage {
                    Text(strings.storageNoSupervisor)
                        .foregroundStyle(Color(uiColor: .secondaryLabel))
                } else {
                    ProgressView()
                }
            }
            if let lifetime = storage?.lifetimeUsed {
                Section {
                    bar(
                        title: strings.storageLifetime,
                        value: strings.storageLifetimeDescription("\(Int(lifetime))%"),
                        fraction: lifetime / 100
                    )
                } footer: {
                    Text(strings.storageLifetimeInfo)
                }
            }
            databaseSection
        }
        .listStyle(.insetGrouped)
        .navigationTitle(strings.storageTitle)
        .navigationBarTitleDisplayMode(.large)
        .task {
            await load()
        }
    }

    private func disk(_ storage: StorageInfo) -> some View {
        bar(
            title: strings.storageUsedSpace,
            value: strings.storageDetailed(gigabytes(storage.used), gigabytes(storage.total)),
            fraction: storage.fractionUsed
        )
    }

    private func bar(title: String, value: String, fraction: Double) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            LabeledContent(title, value: value)
            ProgressView(value: fraction)
                .tint(Color.haPrimary)
        }
        .padding(.vertical, 4)
    }

    @ViewBuilder
    private var databaseSection: some View {
        Section {
            if let database {
                LabeledContent(strings.databaseSize, value: bytes(database.totalBytes))
                if let free = database.freeBytes {
                    LabeledContent(strings.databaseUnusedSpace, value: bytes(free))
                }
                if let wal = database.walBytes {
                    Text(strings.databaseWAL(bytes(wal)))
                        .foregroundStyle(Color(uiColor: .secondaryLabel))
                }
                ForEach(database.entities.prefix(Self.listedEntities)) { entity in
                    entityRow(entity)
                }
            }
            Button {
                Task {
                    await calculate()
                }
            } label: {
                HStack {
                    Text(database == nil ? strings.databaseCalculate : strings.databaseRecalculate)
                    if isCalculating {
                        Spacer()
                        ProgressView()
                    }
                }
            }
            .disabled(isCalculating)
        } header: {
            Text(strings.databaseTitle)
        } footer: {
            VStack(alignment: .leading, spacing: 4) {
                Text(isCalculating ? strings.databaseAnalyzing : strings.databaseDescription)
                if let generatedAt = database?.generatedAt, !isCalculating {
                    let formatter = RelativeDateTimeFormatter()
                    Text(strings.databaseAsOf(formatter.localizedString(for: generatedAt, relativeTo: now ?? Date())))
                }
            }
        }
    }

    private func entityRow(_ entity: DatabaseEntityUsage) -> some View {
        LabeledContent {
            Text(entity.bytes.map(bytes) ?? "\(entity.states)")
        } label: {
            VStack(alignment: .leading, spacing: 2) {
                if let entityId = entity.entityId {
                    Text(context.entityName(entityId))
                    Text(entityId)
                        .font(.footnote)
                        .foregroundStyle(Color(uiColor: .secondaryLabel))
                } else {
                    Text(strings.databaseUnknown)
                }
            }
        }
    }

    private func gigabytes(_ value: Double) -> String {
        "\(value.formatted(.number.precision(.fractionLength(0 ... 1)).locale(locale))) GB"
    }

    private func bytes(_ value: Double) -> String {
        Measurement(value: value, unit: UnitInformationStorage.bytes)
            .formatted(.byteCount(style: .file).locale(locale))
    }

    private func load() async {
        if host.context.hass.components.contains("hassio") || host.context.hass.components.isEmpty,
           case let .success(value) = await host.system(.supervisor(.host)) {
            storage = StorageInfo(value: value)
        }
        hasLoadedStorage = true
        if case let .success(value) = await host.system(.databaseUsage(refresh: false)) {
            database = DatabaseUsage(value: value)
        }
    }

    private func calculate() async {
        isCalculating = true
        defer { isCalculating = false }
        if case let .success(value) = await host.system(.databaseUsage(refresh: true)) {
            database = DatabaseUsage(value: value) ?? database
        }
    }
}

#Preview {
    NavigationStack {
        DashboardStoragePage(host: DashboardPanelsPreviewHost())
    }
    .environmentObject(DashboardPreviewFixtures.context)
}
