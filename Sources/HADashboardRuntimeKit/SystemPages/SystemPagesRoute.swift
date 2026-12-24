import Foundation

/// The frontend addresses the system's pages, the developer tools and the discovery browsers are
/// drawn at: what an address names (``init(address:)``), with its path parameters and the query
/// its page reads, and the address a page is at (``address``).
///
/// An address is read as the frontend's router reads it: a trailing slash is nothing, the old
/// `/developer-tools/…` and `/config/developer-tools/…` are `/config/tools/…`, and a page that
/// reads a query keeps it whole, to read from it what it shows (``SystemPagesQuery``).
public enum SystemPagesRoute: Equatable, Sendable {
    // MARK: Backups

    /// `/config/backup`, `/config/backup/overview`: the backups' overview.
    case backupOverview
    /// `/config/backup/backups`: every backup; the query filters them (`type`, `location`, `search`).
    case backups(SystemPagesQuery)
    /// `/config/backup/details/<id>`: one backup.
    case backupDetails(id: String)
    /// `/config/backup/settings`: the automatic backups' settings.
    case backupSettings
    /// `/config/backup/app-update-backups`: what is backed up before an app's update.
    case backupAppUpdates
    /// `/config/backup/location/<agent>`: one location's settings.
    case backupLocation(agentId: String)

    // MARK: Core settings and logs

    /// `/config/general`: the home's information.
    case general
    /// `/config/logs`: the logs; the query says which (`provider`, `search`, `raw`, `level`,
    /// `integration`).
    case logs(SystemPagesQuery)
    /// `/config/repairs?dialog=system-health`: the system information, over the repairs.
    case systemInformation
    /// `/config/entity-id-format`: how entity ids are made.
    case entityIdFormat
    /// `/config/ai`: the AI tasks' preferences.
    case ai
    /// `/config/labs`: the preview features; the query names one (`domain`, `preview_feature`).
    case labs(SystemPagesQuery)

    // MARK: Machine: network, storage, hardware

    /// `/config/network`
    case network
    /// `/config/storage`
    case storage
    /// `/config/hardware`, `/config/hardware/overview`
    case hardware
    /// `/config/hardware/all`: every device the Supervisor sees. A server without one has no such
    /// list: see ``resolved(hasSupervisor:)``.
    case hardwareAll

    // MARK: Developer tools and discovery

    /// `/config/tools/state`: the states; the query says what is shown (`search`, `open`, filters).
    case toolsState(SystemPagesQuery)
    /// `/config/tools/action`: performing an action; the query names it (`service`).
    case toolsAction(SystemPagesQuery)
    /// `/config/tools/template`
    case toolsTemplate
    /// `/config/tools/event`
    case toolsEvent
    /// `/config/tools/statistics`: the statistics; the query filters them.
    case toolsStatistics(SystemPagesQuery)
    /// `/config/dhcp`: what DHCP discovered; the query names a device (`mac_address`).
    case dhcp(SystemPagesQuery)
    /// `/config/ssdp`: what SSDP discovered.
    case ssdp(SystemPagesQuery)
    /// `/config/zeroconf`: what Zeroconf discovered.
    case zeroconf(SystemPagesQuery)

    /// The page a frontend address names, or `nil` when it is none of these pages'.
    public init?(address: String) {
        let (rawPath, query) = SystemPagesQuery.split(address)
        let path = Self.canonical(rawPath)
        if let route = Self.fixed(path, query) {
            self = route
            return
        }
        for (prefix, make) in Self.identified where path.hasPrefix(prefix) {
            let id = String(path.dropFirst(prefix.count))
            if !id.isEmpty, !id.contains("/") {
                self = make(id.removingPercentEncoding ?? id)
                return
            }
        }
        return nil
    }

    /// The frontend address of the page.
    public var address: String {
        switch self {
        case .backupOverview: "/config/backup/overview"
        case let .backups(query): query.address("/config/backup/backups")
        case let .backupDetails(id): "/config/backup/details/\(Self.encoded(id))"
        case .backupSettings: "/config/backup/settings"
        case .backupAppUpdates: "/config/backup/app-update-backups"
        case let .backupLocation(agentId): "/config/backup/location/\(Self.encoded(agentId))"
        case .general: "/config/general"
        case let .logs(query): query.address("/config/logs")
        case .systemInformation: "/config/repairs?dialog=system-health"
        case .entityIdFormat: "/config/entity-id-format"
        case .ai: "/config/ai"
        case let .labs(query): query.address("/config/labs")
        case .network: "/config/network"
        case .storage: "/config/storage"
        case .hardware: "/config/hardware/overview"
        case .hardwareAll: "/config/hardware/all"
        case let .toolsState(query): query.address("/config/tools/state")
        case let .toolsAction(query): query.address("/config/tools/action")
        case .toolsTemplate: "/config/tools/template"
        case .toolsEvent: "/config/tools/event"
        case let .toolsStatistics(query): query.address("/config/tools/statistics")
        case let .dhcp(query): query.address("/config/dhcp")
        case let .ssdp(query): query.address("/config/ssdp")
        case let .zeroconf(query): query.address("/config/zeroconf")
        }
    }

    /// `/developer-tools` and `/config/developer-tools` moved to `/config/tools`
    /// (`src/layouts/home-assistant.ts`).
    private static func canonical(_ path: String) -> String {
        for old in ["/config/developer-tools", "/developer-tools"] where path == old || path.hasPrefix(old + "/") {
            return "/config/tools" + path.dropFirst(old.count)
        }
        return path
    }

    private static func fixed(_ path: String, _ query: SystemPagesQuery) -> SystemPagesRoute? {
        switch path {
        case "/config/backup", "/config/backup/overview": .backupOverview
        case "/config/backup/backups": .backups(query)
        case "/config/backup/settings": .backupSettings
        case "/config/backup/app-update-backups": .backupAppUpdates
        case "/config/general": .general
        case "/config/logs": .logs(query)
        case "/config/repairs": query["dialog"] == "system-health" ? .systemInformation : nil
        case "/config/entity-id-format": .entityIdFormat
        case "/config/ai": .ai
        case "/config/labs": .labs(query)
        case "/config/network": .network
        case "/config/storage": .storage
        case "/config/hardware", "/config/hardware/overview": .hardware
        case "/config/hardware/all": .hardwareAll
        case "/config/tools/state": .toolsState(query)
        case "/config/tools/action": .toolsAction(query)
        case "/config/tools/template": .toolsTemplate
        case "/config/tools/event": .toolsEvent
        case "/config/tools/statistics": .toolsStatistics(query)
        case "/config/dhcp": .dhcp(query)
        case "/config/ssdp": .ssdp(query)
        case "/config/zeroconf": .zeroconf(query)
        default: nil
        }
    }

    /// The addresses that end with an id, by what comes before it.
    private static let identified: [(prefix: String, make: @Sendable (String) -> SystemPagesRoute)] = [
        ("/config/backup/details/", { .backupDetails(id: $0) }),
        ("/config/backup/location/", { .backupLocation(agentId: $0) }),
    ]

    private static func encoded(_ id: String) -> String {
        id.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed.subtracting(CharacterSet(charactersIn: "/")))
            ?? id
    }

    /// The page an address leads to on this server: the list of all hardware is the Supervisor's,
    /// so a server without one is shown the hardware overview instead, as the frontend redirects
    /// `/config/hardware/all` (`ha-config-hardware`'s `beforeRender`).
    public func resolved(hasSupervisor: Bool) -> SystemPagesRoute {
        self == .hardwareAll && !hasSupervisor ? .hardware : self
    }
}
