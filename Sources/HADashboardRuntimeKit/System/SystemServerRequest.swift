import Foundation

/// What the system's settings pages and the developer tools read from the server or ask it to do,
/// with the fields their command is sent with, as the frontend sends them. Which command that is,
/// is the host's to name.
public enum SystemServerRequest: Equatable, Sendable {
    /// How the server is set up: its name, location, units, version (`get_config`).
    case coreConfiguration
    /// What the integrations logged at warning or above, grouped (`system_log/list`).
    case systemLog
    /// Renames the home (`config/core/update` with its `location_name`).
    case setLocationName(String)
    /// The server's log file, as text (`GET /api/error_log`), answered as a string.
    case errorLog
    /// Checks the YAML configuration (`POST /api/config/core/check_config`).
    case checkConfiguration
    /// The server's network adapters and which of them it listens on (`network`).
    case network
    /// The addresses the server is reached at (`network/url`).
    case networkURLs
    /// The board the server runs on, as the hardware integrations tell it (`hardware/info`).
    case hardware
    /// A part of the Supervisor's own API, on servers that run one.
    case supervisor(SupervisorEndpoint)
    /// Which tables, entities and statistics take the most room in the database
    /// (`recorder/database_usage`): the last report of the past hour, or a new one when asked to
    /// work it out again.
    case databaseUsage(refresh: Bool)
    /// The backups, and how the automatic ones went (`backup/info`).
    case backups
    /// Makes a backup the way the automatic ones are made
    /// (`backup/generate_with_automatic_settings`).
    case createBackup
    /// What the server shares with Home Assistant's analytics (`analytics`).
    case analytics
    /// Shares, or stops sharing, parts of the analytics (`analytics/preferences`).
    case setAnalytics(AnalyticsPreferences)
    /// The Assist pipelines, and which one is preferred (`assist_pipeline/pipeline/list`).
    case assistPipelines
    /// Which entities each voice assistant is given (`homeassistant/expose_entity/list`).
    case exposedEntities
    /// The user's own dashboards (`lovelace/dashboards/list`).
    case dashboards
    /// The sidebar's panels, the built-in dashboards among them (`get_panels`).
    case panels
    /// Every action the integrations offer, by domain (`get_services`).
    case actions
    /// Performs an action with what is written for it, and hands back what it answers when it
    /// answers (`execute_script`, as the developer tools do).
    case performAction(
        domain: String,
        service: String,
        data: HADashboardValue,
        target: HADashboardValue?,
        returnsResponse: Bool
    )
    /// What the recorder keeps long-term statistics of (`recorder/list_statistic_ids`).
    case statisticIds
    /// What is wrong with the statistics (`recorder/validate_statistics`).
    case validateStatistics
    /// Makes an event happen, with its data (`fire_event`).
    case fireEvent(type: String, data: HADashboardValue)
    /// How Assist's own agent understands sentences, without acting on them
    /// (`conversation/agent/homeassistant/debug`).
    case parseSentences([String], language: String)
    /// How long each integration's setup took (`integration/setup_info`), for the slowest ones the
    /// startup details list.
    case integrationSetups

    /// The fields the command is sent with, besides its type.
    public var data: HADashboardValue {
        switch self {
        case .coreConfiguration, .systemLog, .errorLog, .checkConfiguration, .network, .networkURLs, .hardware,
             .backups, .createBackup, .analytics, .assistPipelines, .exposedEntities, .dashboards, .panels, .actions,
             .validateStatistics, .integrationSetups:
            [:]
        case let .supervisor(endpoint):
            ["endpoint": .string(endpoint.rawValue), "method": "get"]
        case let .setAnalytics(preferences):
            ["preferences": preferences.value]
        case let .performAction(domain, service, data, target, returnsResponse):
            Self.performActionData(
                domain: domain,
                service: service,
                data: data,
                target: target,
                returnsResponse: returnsResponse
            )
        case .statisticIds:
            ["statistic_type": .null]
        case let .setLocationName(name):
            ["location_name": .string(name)]
        case let .parseSentences(sentences, language):
            ["sentences": .array(sentences.map(HADashboardValue.string)), "language": .string(language)]
        case let .databaseUsage(refresh):
            ["refresh": .bool(refresh)]
        case let .fireEvent(type, data):
            ["event_type": .string(type), "event_data": data]
        }
    }

    /// `execute_script` with one step, as the developer tools' actions page sends it: the step
    /// keeps what the action answers in a variable and the script stops on it.
    private static func performActionData(
        domain: String,
        service: String,
        data: HADashboardValue,
        target: HADashboardValue?,
        returnsResponse: Bool
    ) -> HADashboardValue {
        var step: [String: HADashboardValue] = ["action": .string("\(domain).\(service)")]
        // Either can be a template, which is a text.
        if !data.isNull, data.objectValue?.isEmpty != true {
            step["data"] = data
        }
        if let target, !target.isNull, target.objectValue?.isEmpty != true {
            step["target"] = target
        }
        guard returnsResponse else {
            return ["sequence": [.object(step)]]
        }
        step["response_variable"] = "service_result"
        return ["sequence": [.object(step), ["stop": "done", "response_variable": "service_result"]]]
    }
}
