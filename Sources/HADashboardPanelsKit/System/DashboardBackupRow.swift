import HADashboardUIKit
import SwiftUI

/// A backup in the backups page's list (`ha-config-backup-backups`' row): its name, when it was
/// made and how large it is, with a lock when it is encrypted everywhere it is kept.
struct DashboardBackupRow: View {
    @Environment(\.locale) private var locale
    let backup: BackupSummary

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(backup.name)
                    .foregroundStyle(Color(uiColor: .label))
                Text([
                    backup.date.formatted(Date.FormatStyle(date: .abbreviated, time: .shortened).locale(locale)),
                    Measurement(value: backup.size, unit: UnitInformationStorage.bytes)
                        .formatted(.byteCount(style: .file).locale(locale)),
                ].joined(separator: " · "))
                    .font(.subheadline)
                    .foregroundStyle(Color(uiColor: .secondaryLabel))
            }
            Spacer(minLength: 8)
            if !backup.locations.isEmpty, backup.locations.allSatisfy(\.isProtected) {
                MaterialDesignIconsImage(icon: .lockIcon, size: 18)
                    .foregroundStyle(Color(uiColor: .secondaryLabel))
            }
        }
    }
}

#Preview {
    List {
        DashboardBackupRow(backup: BackupSummary(
            id: "a",
            name: "Automatic backup 2026.12.1",
            date: Date(),
            locations: [BackupLocation(agentId: "backup.local", size: 412_000_000, isProtected: true)],
            isAutomatic: true
        ))
    }
}
