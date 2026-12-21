import Foundation

/// How much room the recorder's database takes, and what takes it (`RecorderDatabaseUsage`).
public struct DatabaseUsage: Equatable, Sendable {
    /// When it was worked out.
    public var generatedAt: Date?
    /// In bytes.
    public var totalBytes: Double
    /// The room inside the database file nothing uses, in bytes.
    public var freeBytes: Double?
    /// The write-ahead log beside the database, in bytes.
    public var walBytes: Double?
    /// The entities whose states take the most room, largest first.
    public var entities: [DatabaseEntityUsage]

    public init(
        generatedAt: Date? = nil,
        totalBytes: Double,
        freeBytes: Double? = nil,
        walBytes: Double? = nil,
        entities: [DatabaseEntityUsage] = []
    ) {
        self.generatedAt = generatedAt
        self.totalBytes = totalBytes
        self.freeBytes = freeBytes
        self.walBytes = walBytes
        self.entities = entities
    }

    /// The usage of a `recorder/database_usage` answer; `nil` when there is no report.
    public init?(value: HADashboardValue) {
        guard let total = value["total_bytes"]?.doubleValue else {
            return nil
        }
        self.init(
            generatedAt: value["generated_at"]?.stringValue.flatMap(BackupsInfo.date(from:)),
            totalBytes: total,
            freeBytes: value["free_bytes"]?.doubleValue,
            walBytes: value["wal_bytes"]?.doubleValue,
            entities: (value["entities"]?.arrayValue ?? []).map(DatabaseEntityUsage.init(value:))
                .sorted { ($0.bytes ?? 0, $0.states) > ($1.bytes ?? 0, $1.states) }
        )
    }
}
