import Foundation

/// What the system's pages, the developer tools and the discovery browsers read from the server
/// or ask it to do: one case per call, with its parameters. Each knows what it is on the wire, as
/// the frontend sends it (``call``): the WebSocket message or the REST call, whether it changes
/// the server, and whether it is destructive.
///
/// The cases are grouped as the pages are: backups, the core's settings and logs, the machine
/// (network, storage, hardware), the developer tools.
public enum SystemPagesServerRequest: Equatable, Sendable {
    // MARK: Backups (`src/data/backup.ts`)

    /// The backups, the manager's state and what the agents failed at (`backup/info`).
    case backupInfo
    /// One backup, with what its agents failed at (`backup/details`).
    case backupDetails(id: String)
    /// Where backups can be kept (`backup/agents/info`).
    case backupAgents
    /// The automatic backups' settings (`backup/config/info`).
    case backupConfig
    /// Changes the automatic backups' settings (`backup/config/update`): only what the update holds.
    case updateBackupConfig(BackupConfigUpdate)
    /// Makes a backup as the automatic ones are made (`backup/generate_with_automatic_settings`).
    case generateAutomaticBackup
    /// Makes a backup of what is chosen (`backup/generate`).
    case generateBackup(BackupGenerateParameters)
    /// Deletes a backup from every location (`backup/delete`).
    case deleteBackup(id: String)
    /// Restores a backup: the server restarts into what it held (`backup/restore`).
    case restoreBackup(BackupRestoreParameters)
    /// Whether a backup can be decrypted with a password while it is downloaded
    /// (`backup/can_decrypt_on_download`). It answers nothing, or fails.
    case canDecryptBackupOnDownload(id: String, agentId: String, password: String)
    /// Signs a path of the server so that it can be opened without the user's token for a short
    /// while (`auth/sign_path`), as the frontend does before a download.
    case signPath(String, expires: Int?)
    /// Hands the server a backup file (`POST /api/backup/upload`).
    case uploadBackup(BackupUpload)

    // MARK: Core settings and logs

    /// How the server is set up: its name, location, units, components, whether it writes a log
    /// file (`get_config`).
    case coreConfig
    /// What the integrations logged at warning or above, grouped (`system_log/list`).
    case systemLog
    /// Empties the system log (the action `system_log.clear`).
    case clearSystemLog
    /// Home Assistant Core's log file, as text (`GET /api/error_log`).
    case errorLog
    /// The last lines of a provider's log through the Supervisor, as text
    /// (`GET /api/hassio/<provider>/logs?lines=`): of the current startup, or of an earlier one.
    case supervisorLog(provider: String, lines: Int, boot: Int)
    /// The apps the Supervisor knows, whose logs it keeps (`supervisor/api` `GET /addons`).
    case installedApps
    /// Changes the home's information (`config/core/update`): only what the update holds.
    case updateCoreConfig(CoreConfigUpdate)
    /// What the server guesses of where it is: units, currency, country, time zone
    /// (`config/core/detect`).
    case detectCoreConfig
    /// Reloads every YAML configuration that can be without a restart (the action
    /// `homeassistant.reload_all`).
    case reloadAll
    /// Restarts Home Assistant, in safe mode or not (the action `homeassistant.restart`).
    case restartHomeAssistant(safeMode: Bool)
    /// The host the Supervisor runs on (`supervisor/api` `GET /host/info`).
    case hostInfo
    /// Reboots the host (`supervisor/api` `POST /host/reboot`).
    case rebootHost
    /// Shuts the host down (`supervisor/api` `POST /host/shutdown`).
    case shutdownHost
    /// What the Supervisor finds unhealthy or unsupported in the installation (`supervisor/api`
    /// `GET /resolution/info`).
    case supervisorResolution
    /// How much processor and memory a container of the Supervisor's uses: `core` or `supervisor`
    /// (`supervisor/api` `GET /<container>/stats`).
    case supervisorContainerStats(container: String)
    /// The integrations' names for their system health checks, in a language
    /// (`frontend/get_translations` of the `system_health` category).
    case systemHealthTranslations(language: String)
    /// How long each integration's setup took (`integration/setup_info`).
    case integrationSetups
    /// What every integration says of itself: its name, whether it is built in, where its
    /// documentation is (`manifest/list`).
    case integrationManifests
    /// The icons every integration has for its actions, triggers or conditions
    /// (`frontend/get_icons`).
    case automationIcons(AutomationIconCategory)
    /// The integration each entity comes from (`entity/source`).
    case entitySources
    /// The preview features the integrations offer, and which are on (`labs/list`).
    case labFeatures
    /// The integrations' words for their preview features, in a language
    /// (`frontend/get_translations` of the `preview_features` category).
    case previewFeatureTranslations(language: String)
    /// Turns a preview feature on or off, after a backup when asked (`labs/update`).
    case updateLabFeature(domain: String, previewFeature: String, enabled: Bool, createBackup: Bool?)
    /// Whether the Supervisor backs up before it updates Home Assistant Core
    /// (`hassio/update/config/info`), which a preview feature's backup switch starts on.
    case supervisorUpdateConfig
    /// Changes what the Supervisor backs up before an update (`hassio/update/config/update`).
    case setSupervisorUpdateConfig(SupervisorUpdateSettings)
    /// How the entity ids of new entities are made (`config/entity_registry/settings/get`).
    case entityRegistrySettings
    /// Changes how the entity ids of new entities are made
    /// (`config/entity_registry/settings/update`): `nil` for the default format.
    case updateEntityIdFormat([EntityIdPart]?)
    /// A text as it would be written in an entity id (`slugify`).
    case slugify(String)
    /// Which AI task entities do what (`ai_task/preferences/get`).
    case aiTaskPreferences
    /// Changes which AI task entities do what (`ai_task/preferences/set`): only what the update
    /// holds.
    case setAITaskPreferences(AITaskPreferencesUpdate)
    /// The language model APIs an AI app can be given (`llm/api/list`).
    case languageModelAPIs
    /// The entries of one integration (`config_entries/get`).
    case configEntries(domain: String)
    /// Enables an entry that was disabled (`config_entries/disable`).
    case enableConfigEntry(entryId: String)
    /// Deletes an entry (`DELETE /api/config/config_entries/entry/<id>`).
    case deleteConfigEntry(entryId: String)

    // MARK: Machine: network, storage, hardware

    /// The server's network adapters and which of them the integrations use (`network`).
    case networkAdapters
    /// Sets which adapters the integrations use, by name; none for Home Assistant to pick
    /// (`network/configure`). Applies after a restart.
    case configureNetworkAdapters([String])
    /// The addresses the server is reached at (`network/url`).
    case networkURLs
    /// Saves the addresses Home Assistant shares with other devices (`config/core/update` with
    /// `external_url` and `internal_url`): `nil` for the one Home Assistant works out.
    case saveNetworkURLs(external: String?, internal: String?)
    /// Whether the user is logged in to Home Assistant Link and its remote connection is on
    /// (`cloud/status`), which the addresses form reads.
    case networkCloudStatus
    /// The HTTP server's configurations: the kept one, the one on trial, the built-in one
    /// (`http/config`).
    case httpConfig
    /// Saves the HTTP server's configuration as a trial, which restarts Home Assistant on it, or
    /// with `nil` drops the one on trial, which restarts it on the kept one
    /// (`http/config/configure`). A wrong one cuts the user off until the server reverts.
    case saveHTTPConfig([String: HADashboardValue]?)
    /// Keeps the HTTP server's configuration on trial (`http/config/promote`).
    case promoteHTTPConfig
    /// The interfaces the Supervisor manages (`GET /network/info`).
    case supervisorNetworkInfo
    /// Changes an interface's addresses, name servers or Wi-Fi network
    /// (`POST /network/interface/<interface>/update`). It can cut the server off the network.
    case updateNetworkInterface(String, options: HADashboardValue)
    /// The Wi-Fi networks an interface sees (`GET /network/interface/<interface>/accesspoints`).
    case scanAccessPoints(interface: String)
    /// Renames the host on the network (`POST /host/options` with its `hostname`).
    case setHostname(String)
    /// The board the server runs on and the radios plugged into it, as the hardware integrations
    /// tell it (`hardware/info`).
    case hardwareInfo
    /// Home Assistant OS: its version and the board it runs on (`GET /os/info`).
    case operatingSystemInfo
    /// The devices the Supervisor sees attached (`GET /hardware/info`).
    case supervisorHardware
    /// The storage the Supervisor mounted beside the data disk (`GET /mounts`).
    case supervisorMounts
    /// Mounts a storage again (`POST /mounts/<name>/reload`).
    case reloadMount(name: String)
    /// Changes where the Supervisor keeps local backups (`POST /mounts/options`): a storage's
    /// name, or `nil` for its own disk.
    case setDefaultBackupMount(name: String?)
    /// The disks the data can be moved to (`GET /os/datadisk/list`).
    case dataDisks
    /// Moves the data to another disk (`POST /os/datadisk/move`): the host reboots and is away
    /// for as long as the move takes.
    case moveDataDisk(device: String)

    // MARK: Developer tools and discovery

    /// Sets what Home Assistant has recorded as an entity's state and attributes, without telling
    /// its device (REST `POST /api/states/<entity_id>`, as `tools-state-sidebar` does).
    case setState(entityId: String, state: String, attributes: HADashboardValue)
    /// The event types something listens to (REST `GET /api/events`).
    case eventListeners
    /// What the recorder keeps long-term statistics of (`recorder/list_statistic_ids`).
    case statisticIds
    /// What is wrong with the statistics (`recorder/validate_statistics`).
    case validateStatistics
    /// Has the recorder raise or withdraw its repairs about the statistics
    /// (`recorder/update_statistics_issues`), as the statistics tool does each time it lists them.
    case updateStatisticsIssues
    /// Changes the unit the stored statistics are said to be in, without converting them
    /// (`recorder/update_statistics_metadata`).
    case updateStatisticsMetadata(statisticId: String, unit: String?, unitClass: String?)
    /// Deletes statistics for good: all of them, or those of a time range
    /// (`recorder/clear_statistics`).
    case clearStatistics(statisticIds: [String], range: DateInterval?)
    /// The periods of statistics over a stretch (`recorder/statistics_during_period`).
    case statisticsDuringPeriod(
        start: Date,
        end: Date?,
        statisticIds: [String],
        period: ToolsStatisticsPeriod,
        types: [String]?
    )
    /// Adds to a statistic's sum from a period on, for good (`recorder/adjust_sum_statistics`).
    case adjustStatisticsSum(statisticId: String, start: Date, adjustment: Double, unit: String?)

    /// What the request is on the wire.
    public var call: SystemPagesServerCall {
        switch self {
        // Backups
        case .backupInfo:
            .read("backup/info")
        case let .backupDetails(id):
            .read("backup/details", ["backup_id": .string(id)])
        case .backupAgents:
            .read("backup/agents/info")
        case .backupConfig:
            .read("backup/config/info")
        case let .updateBackupConfig(update):
            .write("backup/config/update", update.value)
        case .generateAutomaticBackup:
            .write("backup/generate_with_automatic_settings")
        case let .generateBackup(parameters):
            .write("backup/generate", parameters.value)
        case let .deleteBackup(id):
            .write("backup/delete", ["backup_id": .string(id)], isDestructive: true)
        case let .restoreBackup(parameters):
            .write("backup/restore", parameters.value, isDestructive: true)
        case let .canDecryptBackupOnDownload(id, agentId, password):
            .read(
                "backup/can_decrypt_on_download",
                ["backup_id": .string(id), "agent_id": .string(agentId), "password": .string(password)]
            )
        case let .uploadBackup(upload):
            .uploadBackup(upload)
        // Developer tools and discovery
        case let .setState(entityId, state, attributes):
            .post("/api/states/\(entityId)", ["state": .string(state), "attributes": attributes])
        case .eventListeners:
            .get("/api/events")
        case .statisticIds:
            .read("recorder/list_statistic_ids")
        case .validateStatistics:
            .read("recorder/validate_statistics")
        case .updateStatisticsIssues:
            .write("recorder/update_statistics_issues")
        case let .updateStatisticsMetadata(statisticId, unit, unitClass):
            // Written as a dictionary: a literal of the value's own would drop the nulls.
            .write("recorder/update_statistics_metadata", .object([
                "statistic_id": .string(statisticId),
                "unit_of_measurement": HADashboardValue(unit),
                "unit_class": HADashboardValue(unitClass),
            ]))
        case let .clearStatistics(statisticIds, range):
            .write("recorder/clear_statistics", ToolsStatisticsFields.clear(statisticIds, range), isDestructive: true)
        case let .statisticsDuringPeriod(start, end, statisticIds, period, types):
            .read("recorder/statistics_during_period", ToolsStatisticsFields.during(
                start: start,
                end: end,
                statisticIds: statisticIds,
                period: period,
                types: types
            ))
        case let .adjustStatisticsSum(statisticId, start, adjustment, unit):
            .write("recorder/adjust_sum_statistics", .object([
                "statistic_id": .string(statisticId),
                "start_time": .string(ToolsDate.iso(start)),
                "adjustment": .number(adjustment),
                "adjustment_unit_of_measurement": HADashboardValue(unit),
            ]), isDestructive: true)
        case let .signPath(path, expires):
            // Signing changes nothing a page shows, but it mints a credential: hosts treat it as a
            // write of its own.
            .write("auth/sign_path", expires.map { ["path": .string(path), "expires": .number(Double($0))] }
                ?? ["path": .string(path)])
        // Machine
        case .networkAdapters:
            .read("network")
        case let .configureNetworkAdapters(adapters):
            .write("network/configure", ["config": ["configured_adapters": HADashboardValue(adapters)]])
        case .networkURLs:
            .read("network/url")
        case let .saveNetworkURLs(externalURL, internalURL):
            .write(
                "config/core/update",
                .object([
                    "external_url": HADashboardValue(externalURL),
                    "internal_url": HADashboardValue(internalURL),
                ])
            )
        case .networkCloudStatus:
            .read("cloud/status")
        case .httpConfig:
            .read("http/config")
        case let .saveHTTPConfig(config):
            .write(
                "http/config/configure",
                .object(["config": config.map(HADashboardValue.object) ?? .null]),
                isDestructive: true
            )
        case .promoteHTTPConfig:
            .write("http/config/promote")
        case .supervisorNetworkInfo:
            .supervisor("/network/info")
        case let .updateNetworkInterface(interface, options):
            .machineSupervisor(
                "/network/interface/\(interface)/update",
                method: "post",
                data: options,
                isDestructive: true
            )
        case let .scanAccessPoints(interface):
            .machineSupervisor("/network/interface/\(interface)/accesspoints")
        case let .setHostname(hostname):
            .machineSupervisor(
                "/host/options",
                method: "post",
                data: ["hostname": .string(hostname)],
                timeout: .standard,
                isDestructive: true
            )
        case .hardwareInfo:
            .read("hardware/info")
        case .operatingSystemInfo:
            .supervisor("/os/info")
        case .supervisorHardware:
            .supervisor("/hardware/info")
        case .supervisorMounts:
            .machineSupervisor("/mounts")
        case let .reloadMount(name):
            .machineSupervisor("/mounts/\(name)/reload", method: "post")
        case let .setDefaultBackupMount(name):
            .setDefaultBackupMount(name)
        case .dataDisks:
            .machineSupervisor("/os/datadisk/list")
        case let .moveDataDisk(device):
            .machineSupervisor(
                "/os/datadisk/move",
                method: "post",
                data: ["device": .string(device)],
                isDestructive: true
            )
        // Core settings and logs
        case .coreConfig:
            .read("get_config")
        case .systemLog:
            .read("system_log/list")
        case .clearSystemLog:
            .service("system_log", "clear")
        case .errorLog:
            .get(LogsPaths.errorLog, answersText: true)
        case let .supervisorLog(provider, lines, boot):
            .get(LogsPaths.supervisorLog(provider: provider, lines: lines, boot: boot), answersText: true)
        case .installedApps:
            .supervisor("/addons")
        case let .updateCoreConfig(update):
            .write("config/core/update", update.value)
        case .detectCoreConfig:
            .read("config/core/detect")
        case .reloadAll:
            .service("homeassistant", "reload_all")
        case let .restartHomeAssistant(safeMode):
            .service("homeassistant", "restart", data: safeMode ? ["safe_mode": true] : nil, isDestructive: true)
        case .hostInfo:
            .supervisor("/host/info")
        case .rebootHost:
            .hostPower("/host/reboot")
        case .shutdownHost:
            .hostPower("/host/shutdown")
        case .supervisorResolution:
            .supervisor("/resolution/info")
        case let .supervisorContainerStats(container):
            .supervisor("/\(container)/stats")
        case let .systemHealthTranslations(language):
            .read("frontend/get_translations", ["language": .string(language), "category": "system_health"])
        case .integrationSetups:
            .read("integration/setup_info")
        case .integrationManifests:
            .read("manifest/list")
        case let .automationIcons(category):
            .read("frontend/get_icons", ["category": .string(category.rawValue)])
        case .entitySources:
            .read("entity/source")
        case .labFeatures:
            .read("labs/list")
        case let .previewFeatureTranslations(language):
            .read("frontend/get_translations", ["language": .string(language), "category": "preview_features"])
        case let .updateLabFeature(domain, previewFeature, enabled, createBackup):
            .write("labs/update", LabPreviewFeature.update(
                domain: domain,
                previewFeature: previewFeature,
                enabled: enabled,
                createBackup: createBackup
            ))
        case .supervisorUpdateConfig:
            .read("hassio/update/config/info")
        case let .setSupervisorUpdateConfig(settings):
            .write("hassio/update/config/update", settings.value)
        case .entityRegistrySettings:
            .read("config/entity_registry/settings/get")
        case let .updateEntityIdFormat(parts):
            .write(
                "config/entity_registry/settings/update",
                .object(["entity_id_parts": parts.map { HADashboardValue($0.map(\.rawValue)) } ?? .null])
            )
        case let .slugify(text):
            .read("slugify", ["text": .string(text)])
        case .aiTaskPreferences:
            .read("ai_task/preferences/get")
        case let .setAITaskPreferences(update):
            .write("ai_task/preferences/set", update.value)
        case .languageModelAPIs:
            .read("llm/api/list")
        case let .configEntries(domain):
            .configEntries(domain: domain)
        case let .enableConfigEntry(entryId):
            .enableConfigEntry(entryId)
        case let .deleteConfigEntry(entryId):
            .deleteConfigEntry(entryId)
        }
    }

    /// Whether the request creates, changes, deletes, restarts or reloads anything.
    public var changesServer: Bool {
        call.changesServer
    }

    /// Whether what it does cannot be taken back, or can lock the user out.
    public var isDestructive: Bool {
        call.isDestructive
    }
}
