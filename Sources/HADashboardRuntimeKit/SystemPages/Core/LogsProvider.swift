import Foundation

/// Something whose logs the logs page shows (`LogProvider` of `data/error_log.ts`): one of the
/// built-in ones, or an installed app, by its slug.
public struct LogsProvider: Equatable, Identifiable, Sendable {
    /// `core`, `supervisor`, `host`…, or an app's slug.
    public var key: String
    public var name: String
    /// Whether it is an installed app.
    public var isApp: Bool

    public var id: String { key }

    public init(key: String, name: String, isApp: Bool = false) {
        self.key = key
        self.name = name
        self.isApp = isApp
    }

    /// The key of Home Assistant Core's logs, which a link without a provider shows
    /// (`DEFAULT_LOG_PROVIDER`).
    public static let coreKey = LogsBuiltInProvider.core.rawValue

    /// The built-in providers, in the frontend's order.
    public static var builtIn: [LogsProvider] {
        LogsBuiltInProvider.allCases.map { LogsProvider(key: $0.rawValue, name: $0.name) }
    }

    /// The installed apps of the Supervisor's `/addons` answer, by name, as the frontend lists
    /// them after the built-in providers: only those with a version, which are the installed ones.
    public static func apps(in value: HADashboardValue) -> [LogsProvider] {
        let addons = value["addons"]?.arrayValue ?? value["data"]?["addons"]?.arrayValue ?? []
        return addons
            .compactMap { addon -> LogsProvider? in
                guard let slug = addon["slug"]?.stringValue, addon["version"]?.stringValue?.isEmpty == false else {
                    return nil
                }
                return LogsProvider(key: slug, name: addon["name"]?.stringValue ?? slug, isApp: true)
            }
            .sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
    }
}
