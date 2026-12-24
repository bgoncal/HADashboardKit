import Foundation

/// The steps of the automatic backups' first setup (`dialog-backup-onboarding`).
public enum BackupSetupStep: String, CaseIterable, Sendable {
    case welcome
    case key
    /// The recommended settings, or one's own.
    case setup
    case schedule
    case data
    case locations

    /// The steps a setup goes through: without the welcome when it was opened from the card that
    /// says the same, and from the choice on when there already is a key.
    public static func steps(skipsWelcome: Bool, hasKey: Bool) -> [BackupSetupStep] {
        if hasKey {
            return [.setup, .schedule, .data, .locations]
        }
        return skipsWelcome ? Array(allCases.dropFirst()) : allCases
    }

    /// Whether going on from the step saves what was chosen so far.
    public var savesOnNext: Bool {
        switch self {
        case .schedule, .data, .locations: true
        case .welcome, .key, .setup: false
        }
    }
}
