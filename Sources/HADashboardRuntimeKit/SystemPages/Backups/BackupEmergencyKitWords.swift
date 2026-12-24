import Foundation

/// The words of the file a user keeps to be able to restore their backups
/// (`backup.emergency_kit_file`), in the user's language.
public struct BackupEmergencyKitWords: Sendable {
    public var title: String
    public var description: String
    public var date: String
    public var instance: String
    public var url: String
    public var encryptionKey: String
    /// Where to read more, with the page's address.
    public var moreInfo: @Sendable (String) -> String

    public init(
        title: String = "Home Assistant Backup Emergency Kit",
        description: String = "This emergency kit contains your backup encryption key. "
            + "You need this key to be able to restore your Home Assistant backups.",
        date: String = "Date:",
        instance: String = "Instance:",
        url: String = "URL:",
        encryptionKey: String = "Encryption key:",
        moreInfo: @escaping @Sendable (String) -> String = { "For more information, visit \($0)" }
    ) {
        self.title = title
        self.description = description
        self.date = date
        self.instance = instance
        self.url = url
        self.encryptionKey = encryptionKey
        self.moreInfo = moreInfo
    }
}
