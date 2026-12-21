import Foundation
import HAIconicKit

/// A tab of the developer tools (`ha-panel-tools`' `TOOLS_TABS`), in their order.
public enum ToolsTab: String, CaseIterable, Sendable {
    case yaml
    case state
    case action
    case actionHistory = "action-history"
    case template
    case event
    case debugConsole = "debug-console"
    case statistics
    case assist

    /// The tab's address on the server.
    public var path: String {
        "/config/tools/\(rawValue)"
    }

    public var icon: MaterialDesignIcons {
        switch self {
        case .yaml: .fileCodeOutlineIcon
        case .state: .formatListBulletedIcon
        case .action: .gestureTapButtonIcon
        case .actionHistory: .historyIcon
        case .template: .codeBracesIcon
        case .event: .lightningBoltOutlineIcon
        case .debugConsole: .consoleIcon
        case .statistics: .chartLineIcon
        case .assist: .commentProcessingOutlineIcon
        }
    }

    /// The integration that has to be loaded for the tab to be listed, if any.
    var component: String? {
        switch self {
        case .actionHistory: "logbook"
        case .debugConsole: "debug_console"
        default: nil
        }
    }

    /// The tabs listed for a server with these integrations.
    public static func listed(components: Set<String>) -> [ToolsTab] {
        allCases.filter { tab in tab.component.map(components.contains) ?? true }
    }

    /// The tab an address names, with the developer tools' old addresses
    /// (`/developer-tools/state`, `/developer-tools/service`) read as their new ones.
    public init?(path: String) {
        let page = path.split(whereSeparator: { $0 == "?" || $0 == "#" }).first.map(String.init) ?? path
        let components = page.split(separator: "/").map(String.init)
        if components.count == 3, components[0] == "config", components[1] == "tools" {
            self.init(rawValue: components[2])
        } else if components.count == 2, components[0] == "developer-tools" {
            self.init(rawValue: components[1] == "service" ? "action" : components[1])
        } else {
            return nil
        }
    }
}
