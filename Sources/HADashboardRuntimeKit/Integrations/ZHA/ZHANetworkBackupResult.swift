import Foundation

/// A backup of the network just read from the coordinator (`ZHANetworkBackupAndMetadata`).
public struct ZHANetworkBackupResult: Equatable, Sendable {
    /// The backup itself, as the server sends it and as it is given back to restore it.
    public var backup: HADashboardValue
    /// Whether the backup holds everything needed to restore the network.
    public var isComplete: Bool

    public init(backup: HADashboardValue, isComplete: Bool) {
        self.backup = backup
        self.isComplete = isComplete
    }

    public init(value: HADashboardValue) {
        self.init(backup: value["backup"] ?? .null, isComplete: value["is_complete"]?.boolValue ?? false)
    }

    /// The name of the file the frontend saves it as, without its extension:
    /// `ZHA backup 2026-12-22T10-00-00.000Z`, with `Incomplete ` before it when it is.
    public var fileBaseName: String {
        var stamp = backup["backup_time"]?.stringValue ?? ""
        if let date = ZHANetworkBackupResult.date(from: stamp) {
            let formatter = ISO8601DateFormatter()
            formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
            formatter.timeZone = TimeZone(identifier: "UTC")
            stamp = formatter.string(from: date)
        }
        let name = "ZHA backup \(stamp.replacingOccurrences(of: ":", with: "-"))"
        return isComplete ? name : "Incomplete \(name)"
    }

    /// The backup as the text of the file: indented JSON, as the frontend writes it.
    public var fileText: String? {
        guard !backup.isNull,
              let data = try? JSONSerialization.data(
                  withJSONObject: backup.anyValue,
                  options: [.prettyPrinted, .sortedKeys]
              ) else {
            return nil
        }
        return String(data: data, encoding: .utf8)
    }

    private static func date(from text: String) -> Date? {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        if let date = formatter.date(from: text) {
            return date
        }
        formatter.formatOptions = [.withInternetDateTime]
        return formatter.date(from: text)
    }
}
