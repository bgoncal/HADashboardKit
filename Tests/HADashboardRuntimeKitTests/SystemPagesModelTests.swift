import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// How the system's pages read the server's answers.
struct SystemPagesModelTests {
    @Test func theSystemListsWhatTheServerHas() {
        #expect(SystemSettingsPage.listed(components: []) == [
            .general, .updates, .repairs, .logs, .entityIdFormat, .analytics, .ai, .labs, .network,
        ])
        #expect(SystemSettingsPage.listed(components: ["backup", "recorder", "hardware"]).contains(.backup))
        #expect(SystemSettingsPage.listed(components: ["recorder"]).contains(.storage))
        #expect(SystemSettingsPage.listed(components: ["hassio"]).contains(.hardware))
        #expect(Set(SystemSettingsPage.allCases.map(\.path)).count == SystemSettingsPage.allCases.count)
    }

    @Test func theCoreConfigurationIsRead() {
        let configuration = CoreConfiguration(value: [
            "location_name": "Home", "latitude": 52.37, "longitude": 4.89, "elevation": 4,
            "unit_system": ["temperature": "°F"], "time_zone": "Europe/Amsterdam", "currency": "EUR",
            "country": "NL", "language": "en", "version": "2026.12.1", "external_url": .null,
            "config_source": "yaml", "components": ["hassio", "backup"],
        ])
        #expect(configuration.locationName == "Home")
        #expect(configuration.elevation == 4)
        #expect(!configuration.isMetric)
        #expect(configuration.isConfiguredInYAML)
        #expect(configuration.externalURL == nil)
        #expect(configuration.components == ["hassio", "backup"])
        #expect(CoreConfiguration(value: ["unit_system": ["temperature": "°C"]]).isMetric)
    }

    @Test func aLogEntryNamesTheIntegrationThatLoggedIt() throws {
        let core = try #require(SystemLogEntry(value: [
            "name": "homeassistant.components.hue.light", "message": ["A", "B"], "level": "ERROR",
            "source": ["components/hue/light.py", 112], "exception": "", "count": 4,
            "timestamp": 1_780_300_800, "first_occurred": 1_780_290_000,
        ]))
        #expect(core.integration == "hue")
        #expect(core.level == .error)
        #expect(core.messages == ["A", "B"])
        #expect(core.source.line == 112)
        #expect(core.firstOccurred == Date(timeIntervalSince1970: 1_780_290_000))
        #expect(!core.isFromCustomIntegration)

        let custom = try #require(SystemLogEntry(value: [
            "name": "some.logger", "message": ["C"], "level": "warning",
            "source": ["custom_components/solar/sensor.py", 4], "timestamp": 0,
        ]))
        #expect(custom.integration == "solar")
        #expect(custom.isFromCustomIntegration)
        #expect(custom.matches(search: "SOLAR"))
        #expect(!custom.matches(search: "hue"))

        let unknown = try #require(SystemLogEntry(value: ["name": "x", "level": "fatal", "source": ["core.py", 1]]))
        #expect(unknown.integration == nil)
        #expect(unknown.level == .unknown)
        #expect(SystemLogEntry(value: ["message": ["no logger"]]) == nil)
    }

    @Test func analyticsNeedBasicAnalytics() {
        let off = AnalyticsPreferences(base: false, usage: false, statistics: false, diagnostics: false)
        #expect(!off.canSet(.usage))
        #expect(off.canSet(.diagnostics))
        let usage = off.setting(.usage, to: true)
        #expect(usage.base == true)
        #expect(usage.usage == true)
        let allOn = AnalyticsPreferences(base: true, usage: true, statistics: true, diagnostics: true)
        let baseOff = allOn.setting(.base, to: false)
        #expect(baseOff == AnalyticsPreferences(base: false, usage: false, statistics: false, diagnostics: true))
        #expect(AnalyticsPreferences(value: ["base": true]).value == ["base": true])
    }

    @Test func backupsAreReadNewestFirst() throws {
        let info = BackupsInfo(value: [
            "backups": [
                [
                    "backup_id": "old", "name": "Old", "date": "2026-12-01T10:00:00.000Z",
                    "agents": ["cloud.cloud": ["size": 10, "protected": true], "backup.local": [
                        "size": 12, "protected": false,
                    ]],
                    "with_automatic_settings": false,
                ],
                ["backup_id": "new", "name": "New", "date": "2026-12-20T10:00:00Z", "with_automatic_settings": true],
                ["name": "No id", "date": "2026-12-20T10:00:00Z"],
            ],
            "last_attempted_automatic_backup": "2026-12-20T10:00:00Z",
            "last_completed_automatic_backup": "2026-12-19T10:00:00Z",
            "state": "create_backup",
        ])
        #expect(info.backups.map(\.id) == ["new", "old"])
        let old = try #require(info.backups.last)
        #expect(old.locations.map(\.agentId) == ["backup.local", "cloud.cloud"])
        #expect(old.size == 12)
        #expect(info.lastAutomaticBackupFailed)
        #expect(info.isCreatingBackup)
        #expect(SystemNavigationSummary.latestBackup(in: [
            "backups": [["backup_id": "a", "date": "2026-12-20T10:00:00Z"]],
        ]) == BackupsInfo.date(from: "2026-12-20T10:00:00Z"))
    }

    @Test func theNetworkSaysWhichAdaptersAreUsed() {
        let network = NetworkInfo(
            network: [
                "adapters": [
                    ["name": "end0", "enabled": true, "default": true, "ipv4": [[
                        "address": "192.0.2.10", "network_prefix": 24,
                    ]], "ipv6": []],
                    ["name": "wlan0", "enabled": false, "default": false, "ipv4": [], "ipv6": []],
                ],
                "configured_adapters": [],
            ],
            urls: ["internal": .null, "external": "https://home.example.com", "cloud": .null]
        )
        #expect(network.adapters.first?.addresses == ["192.0.2.10/24"])
        #expect(network.isAutoConfigured)
        #expect(network.isUsed(network.adapters[0]))
        #expect(!network.isUsed(network.adapters[1]))
        #expect(network.externalURL == "https://home.example.com")
        var configured = network
        configured.configuredAdapters = ["wlan0"]
        #expect(configured.isUsed(configured.adapters[1]))
    }

    @Test func storageAndHardwareAreRead() throws {
        let storage = try #require(StorageInfo(value: [
            "disk_total": 100,
            "disk_used": 30,
            "disk_free": 70,
            "disk_life_time": 4,
        ]))
        #expect(storage.fractionUsed == 0.3)
        #expect(storage.lifetimeUsed == 4)
        #expect(StorageInfo(value: [:]) == nil)

        let fromOS = HardwareInfo(
            hardware: ["hardware": []],
            operatingSystem: ["board": "rpi4-64"],
            supervisorDevices: nil
        )
        #expect(fromOS.boardName == "Raspberry Pi 4")
        #expect(fromOS.boardId == "rpi4-64")
        let fromIntegration = HardwareInfo(
            hardware: ["hardware": [
                ["board": ["hassio_board_id": "yellow"], "name": "Home Assistant Yellow", "url": "javascript:x"],
                ["board": .null, "dongle": ["manufacturer": "Nabu Casa", "description": "ZBT-2"], "name": "ZBT-2"],
            ]],
            operatingSystem: ["board": "ova"],
            supervisorDevices: ["devices": [["name": "ttyUSB0", "subsystem": "tty", "dev_path": "/dev/ttyUSB0"]]]
        )
        #expect(fromIntegration.boardName == "Home Assistant Yellow")
        #expect(fromIntegration.documentationURL == nil)
        #expect(fromIntegration.dongles.map(\.name) == ["ZBT-2"])
        #expect(fromIntegration.devices.map(\.devicePath) == ["/dev/ttyUSB0"])
        #expect(HardwareBoard.name(of: "unknown") == nil)
    }

    @Test func theDatabaseIsListedLargestFirst() throws {
        let usage = try #require(DatabaseUsage(value: [
            "total_bytes": 1000, "free_bytes": 10, "wal_bytes": .null,
            "entities": [
                ["entity_id": "a", "states": 1, "states_bytes": 10, "attributes_bytes": 5],
                ["entity_id": "b", "states": 2, "states_bytes": 100, "attributes_bytes": .null],
                ["entity_id": .null, "states": 3, "states_bytes": .null, "attributes_bytes": .null],
            ],
        ]))
        #expect(usage.entities.map(\.entityId) == ["b", "a", nil])
        #expect(usage.entities[1].bytes == 15)
        #expect(usage.walBytes == nil)
        #expect(DatabaseUsage(value: .null) == nil)
    }

    @Test func voiceAssistantsAreRead() {
        let pipelines = AssistPipelineList(value: [
            "pipelines": [["id": "b", "name": "Zulu"], ["id": "c", "name": "Alpha"], ["id": "a", "name": "Mine"]],
            "preferred_pipeline": "a",
        ])
        #expect(pipelines.pipelines.map(\.id) == ["a", "c", "b"])
        let exposed = ExposedEntities(value: ["exposed_entities": [
            "light.a": ["conversation": true, "cloud.alexa": false],
            "light.b": ["conversation": false],
            "light.c": ["cloud.google_assistant": true, "new.assistant": true],
        ]])
        #expect(exposed.entityIds(exposedTo: .assist) == ["light.a"])
        #expect(exposed.assistants["light.b"] == nil)
        #expect(exposed.assistants["light.c"] == [.googleAssistant, .unknown])
    }

    @Test func dashboardsListTheBuiltInOnesFirst() {
        let items = DashboardListItem.items(
            dashboards: [
                ["url_path": "z-dash", "title": "Zulu", "mode": "yaml"],
                ["url_path": "a-dash", "title": "Alpha", "require_admin": true],
            ],
            panels: ["energy": ["url_path": "energy", "icon": "mdi:lightning-bolt"], "home": ["url_path": "home"]]
        )
        #expect(items.map(\.urlPath) == ["home", "energy", "a-dash", "z-dash"])
        #expect(items[0].isBuiltIn)
        #expect(items[3].isYAML)
        #expect(items[2].requiresAdmin)
    }

    @Test func actionsAndStatisticsAreRead() {
        let actions = ServerAction.actions(in: [
            "weather": ["get_forecasts": [
                "target": ["entity": []], "response": ["optional": false],
                "fields": ["type": ["example": "daily", "required": true], "advanced": ["fields": [
                    "extra": ["example": "1"],
                ]]],
            ]],
            "light": ["turn_on": ["fields": [:]]],
        ])
        #expect(actions.map(\.id) == ["light.turn_on", "weather.get_forecasts"])
        #expect(actions[1].returnsResponse)
        #expect(actions[1].fields.map(\.key) == ["type", "extra"])
        #expect(
            actions[1].yamlTemplate == "action: weather.get_forecasts\ntarget: {}\ndata:\n  type: daily\n  extra: 1"
        )
        #expect(actions[0].yamlTemplate == "action: light.turn_on\ndata: {}")

        let statistics = StatisticSummary.statistics(
            ids: [["statistic_id": "b"], ["statistic_id": "a", "statistics_unit_of_measurement": "kWh"]],
            issues: ["b": [["type": "no_state"]], "gone": [["type": "entity_no_longer_recorded"]]]
        )
        #expect(statistics.map(\.id) == ["b", "gone", "a"])
        #expect(statistics[0].issues == ["no_state"])
    }

    @Test func theConfigurationCheckAndTheReloadableDomainsAreRead() {
        #expect(ConfigurationCheck(value: ["result": "valid", "errors": .null]) == ConfigurationCheck(isValid: true))
        #expect(ConfigurationCheck(value: ["result": "invalid", "errors": "bad"]).errors == "bad")
        let actions = ServerAction.actions(in: [
            "zone": ["reload": [:]], "automation": ["reload": [:], "trigger": [:]], "light": ["turn_on": [:]],
        ])
        #expect(ConfigurationCheck.reloadableDomains(in: actions) == ["automation", "zone"])
    }

    @Test func parsedSentencesKeepTheirOrderAndSayWhatMatched() {
        let results = ParsedSentence.results(
            sentences: ["turn on the lamp", "nonsense", "beyond the answer"],
            value: ["results": [
                [
                    "intent": ["name": "HassTurnOn"], "slots": ["name": "lamp"],
                    "details": ["name": ["value": "light.lamp", "text": "lamp"]], "source": "builtin",
                ],
                .null,
            ]]
        )
        #expect(results.map(\.intent) == ["HassTurnOn", nil, nil])
        #expect(results[0].slots == ["name": "lamp"])
        #expect(SystemServerRequest.parseSentences(["a"], language: "en").data == [
            "sentences": ["a"], "language": "en",
        ])
    }

    @Test func toolsTabsAreFoundByAddress() {
        #expect(ToolsTab(path: "/config/tools/state") == .state)
        #expect(ToolsTab(path: "/developer-tools/service") == .action)
        #expect(ToolsTab(path: "/developer-tools/template?x=1") == .template)
        #expect(ToolsTab(path: "/config/tools") == nil)
        #expect(ToolsTab.listed(components: []).contains(.actionHistory) == false)
        #expect(ToolsTab.listed(components: ["logbook"]).contains(.actionHistory))
        #expect(AboutLink.allCases.allSatisfy { $0.url.host == "www.home-assistant.io" })
    }
}
