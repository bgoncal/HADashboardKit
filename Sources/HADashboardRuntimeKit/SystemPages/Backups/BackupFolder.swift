import Foundation

/// The folders a backup can hold besides Home Assistant's own (`data_picker.*` of the frontend).
public enum BackupFolder: String, CaseIterable, Sendable {
    case media
    case share
    case ssl
    case localApps = "addons/local"
    /// A folder this version does not know, written as the server names it.
    case unknown
}
