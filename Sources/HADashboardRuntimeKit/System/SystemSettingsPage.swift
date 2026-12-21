import Foundation
import HAIconicKit

/// A page the system's list leads to: the frontend's `configSections.general`
/// (`panels/config/config-sections.ts`), in its order.
public enum SystemSettingsPage: String, CaseIterable, Sendable {
    case general
    case updates
    case repairs
    case logs
    case backup
    case entityIdFormat = "entity_id_format"
    case analytics
    case ai
    case labs
    case network
    case storage
    case hardware

    /// The page's address on the server.
    public var path: String {
        switch self {
        case .general: "/config/general"
        case .updates: "/config/updates"
        case .repairs: "/config/repairs"
        case .logs: "/config/logs"
        case .backup: "/config/backup"
        case .entityIdFormat: "/config/entity-id-format"
        case .analytics: "/config/analytics"
        case .ai: "/config/ai"
        case .labs: "/config/labs"
        case .network: "/config/network"
        case .storage: "/config/storage"
        case .hardware: "/config/hardware"
        }
    }

    public var icon: MaterialDesignIcons {
        switch self {
        case .general: .cogIcon
        case .updates: .updateIcon
        case .repairs: .screwdriverIcon
        case .logs: .textBoxOutlineIcon
        case .backup: .backupRestoreIcon
        case .entityIdFormat: .renameOutlineIcon
        case .analytics: .shapeIcon
        case .ai: .starFourPointsIcon
        case .labs: .flaskIcon
        case .network: .networkIcon
        case .storage: .databaseIcon
        case .hardware: .memoryIcon
        }
    }

    /// The integrations one of which has to be loaded for the page to be listed. None for a page
    /// that is always there.
    var components: [String] {
        switch self {
        case .backup: ["backup"]
        case .storage: ["hassio", "recorder"]
        case .hardware: ["hassio", "hardware"]
        case .general, .updates, .repairs, .logs, .entityIdFormat, .analytics, .ai, .labs, .network: []
        }
    }

    /// Whether the page is listed for a server with these integrations: `canShowPage`.
    public func isListed(components loaded: Set<String>) -> Bool {
        components.isEmpty || components.contains(where: loaded.contains)
    }

    /// The pages the system's list shows for a server with these integrations, in order.
    public static func listed(components: Set<String>) -> [SystemSettingsPage] {
        allCases.filter { $0.isListed(components: components) }
    }
}
