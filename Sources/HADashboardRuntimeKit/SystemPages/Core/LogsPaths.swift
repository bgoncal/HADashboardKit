import Foundation

/// Where the server serves its logs over the REST API, as `data/error_log.ts` and
/// `data/hassio/supervisor.ts` write the paths.
public enum LogsPaths {
    /// How many lines the raw log shows (`NUMBER_OF_LINES` of `error-log-card.ts`).
    public static let shownLineCount = 100
    /// How many lines a download holds unless another count is picked (`DEFAULT_LINE_COUNT`).
    public static let defaultDownloadLineCount = 500
    /// The counts the download's dialog offers.
    public static let downloadLineCounts = [100, 500, 1000, 5000, 10000]

    /// Home Assistant Core's log file, on a server without a Supervisor.
    public static let errorLog = "/api/error_log"

    /// A provider's part of the Supervisor's API: an app's slug has an underscore.
    private static func segment(_ provider: String) -> String {
        provider.contains("_") ? "addons/\(provider)" : provider
    }

    /// The last lines of a provider's log through the Supervisor (`getHassioLogDownloadLinesUrl`):
    /// of the current startup, or of an earlier one (`boot` below zero).
    public static func supervisorLog(provider: String, lines: Int, boot: Int = 0) -> String {
        "/api/hassio/\(segment(provider))/logs\(boot != 0 ? "/boots/\(boot)" : "")?lines=\(lines)"
    }

    /// The whole of a provider's log through the Supervisor (`getHassioLogDownloadUrl`).
    public static func supervisorLog(provider: String) -> String {
        "/api/hassio/\(segment(provider))/logs"
    }

    /// What Core's log is downloaded from (`getErrorLogDownloadUrl`): the Supervisor's latest
    /// log when there is one, the log file otherwise.
    public static func coreDownload(hasSupervisor: Bool) -> String {
        hasSupervisor ? "/api/hassio/core/logs/latest" : errorLog
    }

    /// The name of the downloaded file: `home-assistant_<time>.log` for Core,
    /// `<provider>_<time>.log` otherwise, the time as ISO 8601 with its colons as dashes.
    public static func fileName(provider: String, at date: Date) -> String {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        let time = formatter.string(from: date).replacingOccurrences(of: ":", with: "-")
        return provider == LogsProvider.coreKey ? "home-assistant_\(time).log" : "\(provider)_\(time).log"
    }
}
