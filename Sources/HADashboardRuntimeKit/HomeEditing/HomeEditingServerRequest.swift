import Foundation

/// What the editors around the home dashboard read from the server or ask it to do, each with its
/// WebSocket command and the fields it is sent with, as the frontend sends them
/// (`src/data/frontend.ts`, and `ha-navigation-picker.ts` for the pages a shortcut can lead to).
public enum HomeEditingServerRequest: Equatable, Sendable {
    /// What the frontend keeps for everyone under a key (`frontend/get_system_data`).
    case systemData(HomeEditingSystemDataKey)
    /// Saves what the frontend keeps for everyone under a key (`frontend/set_system_data`): the
    /// whole of it, as the frontend does.
    case saveSystemData(HomeEditingSystemDataKey, HADashboardValue)
    /// The sidebar's panels (`get_panels`): what a shortcut can lead to, and whether the old
    /// overview is still there.
    case panels
    /// The configuration of one of the user's dashboards (`lovelace/config`), whose views a
    /// shortcut can lead to. The dashboard at `/lovelace` has no address of its own.
    case dashboardConfiguration(urlPath: String)
    /// The apps with a page (the Supervisor's `/ingress/panels`), where there is a Supervisor.
    case appPanels

    /// The WebSocket command (`type`).
    public var command: String {
        switch self {
        case .systemData: "frontend/get_system_data"
        case .saveSystemData: "frontend/set_system_data"
        case .panels: "get_panels"
        case .dashboardConfiguration: "lovelace/config"
        case .appPanels: AppsServerMessage.supervisorCommand
        }
    }

    /// The fields the command is sent with, besides its type.
    public var data: HADashboardValue {
        switch self {
        case let .systemData(key):
            ["key": .string(key.rawValue)]
        case let .saveSystemData(key, value):
            ["key": .string(key.rawValue), "value": value]
        case .panels:
            [:]
        case let .dashboardConfiguration(urlPath):
            ["url_path": urlPath == "lovelace" ? .null : .string(urlPath), "force": false]
        case .appPanels:
            ["endpoint": "/ingress/panels", "method": .string(AppsSupervisorMethod.get.rawValue)]
        }
    }

    /// The whole message: the fields with the command as their `type`.
    public var message: HADashboardValue {
        .object((data.objectValue ?? [:]).merging(["type": .string(command)]) { _, type in type })
    }

    /// Whether it changes anything on the server.
    public var changesServer: Bool {
        switch self {
        case .systemData, .panels, .dashboardConfiguration, .appPanels: false
        case .saveSystemData: true
        }
    }

    /// Whether what it does cannot be taken back. Nothing here is: a save replaces settings that
    /// can be set again.
    public var isDestructive: Bool {
        false
    }

    /// Whether the server only does it for an administrator.
    public var requiresAdmin: Bool {
        switch self {
        case .saveSystemData: true
        case .systemData, .panels, .dashboardConfiguration, .appPanels: false
        }
    }
}
