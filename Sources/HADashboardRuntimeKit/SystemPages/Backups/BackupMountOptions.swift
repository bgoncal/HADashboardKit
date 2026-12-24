import Foundation

/// The storages a backup made by the Supervisor's actions can go to (`ha-mount-picker`), of a
/// `GET /mounts` answer: those used for backups, the one in use first, then by name.
public struct BackupMountOptions: Equatable, Sendable {
    /// What the data disk itself is called in the answer.
    static let dataDisk = "/backup"

    public var mounts: [SupervisorMount]
    /// The storage in use; `nil` for the data disk.
    public var defaultMount: String?

    /// The data disk comes first when it is the one in use, last otherwise.
    public var offersDataDiskFirst: Bool {
        defaultMount == nil
    }

    public init(value: HADashboardValue) {
        let named = value["default_backup_mount"]?.stringValue.flatMap { $0.isEmpty || $0 == Self.dataDisk ? nil : $0 }
        defaultMount = named
        mounts = SupervisorMount.list(value: value)
            .filter { $0.usage == .backup && [.cifs, .disk, .nfs].contains($0.type) }
            .sorted { first, second in
                if (first.name == named) != (second.name == named) {
                    return first.name == named
                }
                return first.name.localizedCaseInsensitiveCompare(second.name) == .orderedAscending
            }
    }
}
