import Foundation

/// What an address of the logs page says to show (`LogsState` of `logs-query-params.ts`): whose
/// logs, the search, and for Home Assistant Core's the integrations and levels they are narrowed
/// to and whether the raw log is shown instead of the errors.
public struct LogsLink: Equatable, Sendable {
    public var provider: String
    public var search: String
    /// Only apply to Home Assistant Core's logs.
    public var integrations: [String]
    /// Only apply to Home Assistant Core's errors, not its raw log.
    public var levels: [SystemLogLevel]
    public var raw: Bool

    public init(
        provider: String = LogsProvider.coreKey,
        search: String = "",
        integrations: [String] = [],
        levels: [SystemLogLevel] = [],
        raw: Bool = false
    ) {
        self.provider = provider
        self.search = search
        self.integrations = integrations
        self.levels = levels
        self.raw = raw
    }

    /// The levels a link can narrow the errors to (`SYSTEM_LOG_LEVELS`): the system log keeps
    /// nothing below a warning.
    public static let levels: [SystemLogLevel] = [.critical, .error, .warning]

    /// What a query says, as `logsLinkFromUrl` reads it: `filter` is the name the search had
    /// before, what narrows Core's logs is dropped for any other provider, and a level the
    /// system log does not keep is dropped.
    public init(query: SystemPagesQuery) {
        let provider = query["provider"].flatMap { $0.isEmpty ? nil : $0 } ?? LogsProvider.coreKey
        let isCore = provider == LogsProvider.coreKey
        self.init(
            provider: provider,
            search: query["search"] ?? query["filter"] ?? "",
            integrations: isCore ? query.all("integration").filter { !$0.isEmpty } : [],
            levels: isCore
                ? query.all("level").map { SystemLogLevel(name: $0) }.filter { Self.levels.contains($0) }
                : [],
            raw: isCore && query["raw"] == "1"
        )
    }

    private var isCore: Bool {
        provider == LogsProvider.coreKey
    }

    /// The query the frontend writes for this (`logsQueryParams`): the default provider is left
    /// out, as everything empty is.
    public var query: SystemPagesQuery {
        var query = SystemPagesQuery()
        query.append("provider", isCore ? nil : provider)
        query.append("search", search)
        if isCore {
            integrations.forEach { query.append("integration", $0) }
            levels.forEach { query.append("level", $0.rawValue) }
            query.append("raw", raw ? "1" : nil)
        }
        return query
    }

    /// The loggers of the picked integrations, as `_getIntegrationLoggers` names them without
    /// their manifests; `nil` when none is picked.
    public var loggers: [String]? {
        integrations.isEmpty
            ? nil
            : integrations.flatMap { ["homeassistant.components.\($0)", "custom_components.\($0)"] }
    }

    /// Whether an entry of the system log is one the link shows, by its level and its logger
    /// (`filterSystemLogItems`); the search is the page's to match.
    public func shows(_ entry: SystemLogEntry) -> Bool {
        if !levels.isEmpty, !levels.contains(entry.level) {
            return false
        }
        if let loggers, !loggers.contains(where: { entry.name == $0 || entry.name.hasPrefix("\($0).") }) {
            return false
        }
        return true
    }
}
