import Foundation

/// The file a user keeps to be able to restore their backups (`generateEmergencyKit`): the
/// encryption key, with the date and the home it belongs to.
public struct BackupEmergencyKit: Equatable, Sendable {
    /// The documentation the file points to.
    public static let documentation = "https://www.home-assistant.io/more-info/backup-emergency-kit"

    public var key: String
    /// The home's name.
    public var locationName: String
    /// The server's address.
    public var serverURL: String
    /// When the file is made, as the profile writes a date with its time.
    public var date: String
    /// The same moment in numbers, which the file is named with.
    public var numericDate: String
    /// Whether the key is the one being replaced, which its file's name says.
    public var isOldKey: Bool

    public init(
        key: String,
        locationName: String,
        serverURL: String,
        date: String,
        numericDate: String,
        isOldKey: Bool = false
    ) {
        self.key = key
        self.locationName = locationName
        self.serverURL = serverURL
        self.date = date
        self.numericDate = numericDate
        self.isOldKey = isOldKey
    }

    /// What the file holds.
    public func text(_ words: BackupEmergencyKitWords) -> String {
        """
        \(words.title)

        \(words.description)

        \(words.date) \(date)

        \(words.instance)
        \(locationName)

        \(words.url)
        \(serverURL)

        \(words.encryptionKey)
        \(key)

        \(words.moreInfo(Self.documentation))
        """
    }

    /// `geneateEmergencyKitFileName`: the date without its comma and with its first space as an
    /// underscore. What a file's name cannot hold becomes a dash.
    public var fileName: String {
        var stamp = numericDate
        if let comma = stamp.firstIndex(of: ",") {
            stamp.remove(at: comma)
        }
        if let space = stamp.firstIndex(where: \.isWhitespace) {
            stamp.replaceSubrange(space ... space, with: "_")
        }
        let safe = String(stamp.map { "/:\\".contains($0) ? "-" : $0 })
        return "home_assistant_backup_emergency_kit_\(isOldKey ? "old_" : "")\(safe).txt"
    }
}
