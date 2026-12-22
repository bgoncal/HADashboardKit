import HADashboardUIKit
import SwiftUI

/// A backup in a list (a row of `ha-config-backup-backups`' table): its name, when it was made and
/// how, and its size.
struct DashboardBackupContentRow: View {
    @Environment(\.dashboardSystemPagesStrings) private var pagesStrings
    @Environment(\.locale) private var locale
    let backup: BackupContent
    let hasSupervisor: Bool

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 2) {
                Text(backup.name)
                    .foregroundStyle(Color(uiColor: .label))
                Text(
                    "\(backup.date.formatted(Date.FormatStyle(date: .abbreviated, time: .shortened).locale(locale)))"
                        + " · \(pagesStrings.backup.name(of: backup.type(hasSupervisor: hasSupervisor)))"
                )
                .font(.footnote)
                .foregroundStyle(Color(uiColor: .secondaryLabel))
            }
            Spacer(minLength: 8)
            if backup.hasFailures {
                MaterialDesignIconsImage(icon: .alertCircleOutlineIcon, size: 18)
                    .foregroundStyle(Color.haErrorColor)
            }
            Text(DashboardBackupSupport.size(backup.size, locale: locale))
                .font(.subheadline)
                .foregroundStyle(Color(uiColor: .secondaryLabel))
        }
    }
}

#Preview {
    List {
        DashboardBackupContentRow(
            backup: BackupContent(
                id: "a",
                name: "Automatic backup 2026.12.3",
                date: Date(),
                agents: [BackupContentAgent(id: "backup.local", size: 412_000_000, isProtected: true)],
                withAutomaticSettings: true
            ),
            hasSupervisor: false
        )
    }
}
