import Foundation

/// What the system's list says about some of its pages under their names
/// (`ha-config-system-navigation`): when the last backup was made, how full the disk is, whether
/// the server is reached from outside, and which board it runs on.
public struct SystemNavigationSummary: Equatable, Sendable {
    public var latestBackup: Date?
    /// In gigabytes, as the Supervisor counts them.
    public var diskUsed: Double?
    public var diskFree: Double?
    public var diskTotal: Double?
    public var hasExternalAccess: Bool
    public var boardName: String?

    public init(
        latestBackup: Date? = nil,
        diskUsed: Double? = nil,
        diskFree: Double? = nil,
        diskTotal: Double? = nil,
        hasExternalAccess: Bool = false,
        boardName: String? = nil
    ) {
        self.latestBackup = latestBackup
        self.diskUsed = diskUsed
        self.diskFree = diskFree
        self.diskTotal = diskTotal
        self.hasExternalAccess = hasExternalAccess
        self.boardName = boardName
    }

    /// How much of the disk is used, rounded to a whole percent, as the storage row says it.
    public var percentUsed: Int? {
        guard let diskTotal, let diskFree, diskTotal > 0 else {
            return nil
        }
        return Int(((diskTotal - diskFree) / diskTotal * 100).rounded())
    }

    /// The newest of the backups in a `backup/info` answer.
    public static func latestBackup(in value: HADashboardValue?) -> Date? {
        BackupsInfo(value: value ?? [:]).backups.map(\.date).max()
    }
}
