import Foundation

/// How long automatic backups are kept (`Retention`): a number of backups, a number of days, or
/// neither for all of them.
public struct BackupRetention: Equatable, Sendable {
    public var copies: Int?
    public var days: Int?

    public init(copies: Int? = nil, days: Int? = nil) {
        self.copies = copies
        self.days = days
    }

    init(value: HADashboardValue?) {
        self.init(copies: value?["copies"]?.intValue, days: value?["days"]?.intValue)
    }

    /// Both fields, `null` for the one that is not set, as the server wants them.
    public var value: HADashboardValue {
        .object([
            "copies": copies.map { .number(Double($0)) } ?? .null,
            "days": days.map { .number(Double($0)) } ?? .null,
        ])
    }
}
