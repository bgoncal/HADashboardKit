import Foundation

/// Why the server writes no log file (`logging.log_file_disabled_reason` of its configuration):
/// the raw log and its download are then unavailable on a server without a Supervisor.
public enum LogFileDisabledReason: String, CaseIterable, Sendable {
    /// `HA_DISABLE_LOG_FILE` is set.
    case environment
    case unknown

    /// The reason in a server's configuration (`get_config`); `nil` when it writes its log file.
    public init?(configuration: HADashboardValue) {
        guard let reason = configuration["logging"]?["log_file_disabled_reason"]?.stringValue else {
            return nil
        }
        self = LogFileDisabledReason(rawValue: reason) ?? .unknown
    }
}
