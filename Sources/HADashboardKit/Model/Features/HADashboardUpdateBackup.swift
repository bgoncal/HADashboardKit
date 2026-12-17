import Foundation

/// Whether an `update-actions` feature backs up before it installs: its `backup`.
public enum HADashboardUpdateBackup: String, Equatable, Sendable, CaseIterable {
    case yes
    case no
    case ask
    /// A value this version of the package does not know.
    case unknown
}
