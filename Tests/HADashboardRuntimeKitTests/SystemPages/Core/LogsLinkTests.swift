import Foundation
import HADashboardRuntimeKit
import Testing

/// The logs page's addresses, as `logs-query-params.ts` reads and writes them, and the paths the
/// logs are served at.
@Suite
struct LogsLinkTests {
    @Test
    func anAddressWithoutAQueryShowsCoresErrors() {
        #expect(LogsLink(query: SystemPagesQuery()) == LogsLink())
        #expect(LogsLink().provider == "core")
        #expect(LogsLink().query.isEmpty)
    }

    @Test
    func theLinksOfTheFrontendAreRead() {
        // `ha-config-integration-page.ts`, `ha-panel-my.ts`, `dialog-config-entry-health.ts`.
        #expect(LogsLink(query: SystemPagesQuery("search=zha")).search == "zha")
        #expect(LogsLink(query: SystemPagesQuery("provider=supervisor")).provider == "supervisor")
        #expect(LogsLink(query: SystemPagesQuery("integration=zwave_js")).integrations == ["zwave_js"])
        // The name the search had before.
        #expect(LogsLink(query: SystemPagesQuery("filter=hue")).search == "hue")
        #expect(LogsLink(query: SystemPagesQuery("search=a&filter=b")).search == "a")
    }

    @Test
    func coresFiltersAreReadForCoreOnly() {
        let core = LogsLink(query: SystemPagesQuery("level=error&level=info&level=warning&integration=hue&raw=1"))
        #expect(core.levels == [.error, .warning])
        #expect(core.integrations == ["hue"])
        #expect(core.raw)
        let host = LogsLink(query: SystemPagesQuery("provider=host&level=error&integration=hue&raw=1&search=usb"))
        #expect(host == LogsLink(provider: "host", search: "usb"))
    }

    @Test
    func theQueryIsWrittenAsTheFrontendWritesIt() {
        let link = LogsLink(search: "time out", integrations: ["hue", "zha"], levels: [.error], raw: true)
        #expect(link.query.string == "search=time%20out&integration=hue&integration=zha&level=error&raw=1")
        #expect(LogsLink(query: link.query) == link)
        #expect(LogsLink(provider: "supervisor", search: "x").query.string == "provider=supervisor&search=x")
        #expect(SystemPagesRoute.logs(link.query).address.hasPrefix("/config/logs?search=time%20out"))
    }

    @Test
    func entriesAreNarrowedByLevelAndLogger() {
        let hue = entry("homeassistant.components.hue.light", .error)
        let custom = entry("custom_components.hue", .warning)
        let other = entry("homeassistant.components.huesync", .error)
        let link = LogsLink(integrations: ["hue"])
        #expect(link.loggers == ["homeassistant.components.hue", "custom_components.hue"])
        #expect(link.shows(hue))
        #expect(link.shows(custom))
        #expect(!link.shows(other))
        #expect(!LogsLink(levels: [.critical]).shows(hue))
        #expect(LogsLink().shows(other))
        #expect(LogsLink().loggers == nil)
    }

    private func entry(_ name: String, _ level: SystemLogLevel) -> SystemLogEntry {
        SystemLogEntry(
            name: name,
            messages: ["Something happened"],
            level: level,
            source: (file: "components/hue/light.py", line: 1),
            timestamp: Date(timeIntervalSince1970: 0)
        )
    }

    @Test
    func theRoutesOfTheLogsAreRead() {
        #expect(SystemPagesRoute(address: "/config/logs") == .logs(SystemPagesQuery()))
        #expect(SystemPagesRoute(address: "/config/logs?search=zha") == .logs(SystemPagesQuery("search=zha")))
        #expect(SystemPagesRoute(address: "/config/logs?provider=supervisor")
            == .logs(SystemPagesQuery("provider=supervisor")))
    }

    @Test
    func providersAreTheFrontendsThenTheInstalledApps() {
        #expect(LogsBuiltInProvider.allCases.map(\.rawValue)
            == ["core", "supervisor", "host", "dns", "audio", "multicast"])
        #expect(LogsProvider.builtIn.map(\.name)
            == ["Home Assistant Core", "Supervisor", "Host", "DNS", "Audio", "Multicast"])
        let apps = LogsProvider.apps(in: [
            "addons": [
                ["slug": "core_samba", "name": "Samba share", "version": .null],
                ["slug": "a0d7b954_vscode", "name": "Studio Code Server", "version": "5.19.3"],
                ["slug": "core_mosquitto", "name": "Mosquitto broker", "version": "6.5.2"],
            ],
        ])
        #expect(apps == [
            LogsProvider(key: "core_mosquitto", name: "Mosquitto broker", isApp: true),
            LogsProvider(key: "a0d7b954_vscode", name: "Studio Code Server", isApp: true),
        ])
    }

    @Test
    func theLogsArePathsOfTheServer() {
        #expect(LogsPaths.errorLog == "/api/error_log")
        #expect(LogsPaths.supervisorLog(provider: "dns") == "/api/hassio/dns/logs")
        #expect(LogsPaths.supervisorLog(provider: "core_samba") == "/api/hassio/addons/core_samba/logs")
        #expect(LogsPaths.supervisorLog(provider: "core", lines: 1000) == "/api/hassio/core/logs?lines=1000")
        #expect(LogsPaths.coreDownload(hasSupervisor: true) == "/api/hassio/core/logs/latest")
        #expect(LogsPaths.coreDownload(hasSupervisor: false) == "/api/error_log")
        #expect(LogsPaths.shownLineCount == 100)
        #expect(LogsPaths.defaultDownloadLineCount == 500)
        #expect(LogsPaths.downloadLineCounts == [100, 500, 1000, 5000, 10000])
        let date = Date(timeIntervalSince1970: 1_797_899_963.5)
        #expect(LogsPaths.fileName(provider: "core", at: date) == "home-assistant_2026-12-22T00-39-23.500Z.log")
        #expect(LogsPaths.fileName(provider: "host", at: date) == "host_2026-12-22T00-39-23.500Z.log")
    }

    @Test
    func theReasonTheLogFileIsDisabledIsRead() {
        #expect(LogFileDisabledReason.allCases.map(\.rawValue) == ["environment", "unknown"])
        #expect(LogFileDisabledReason(configuration: ["logging": ["log_file_disabled_reason": "environment"]])
            == .environment)
        #expect(LogFileDisabledReason(configuration: ["logging": ["log_file_disabled_reason": "other"]]) == .unknown)
        #expect(LogFileDisabledReason(configuration: ["logging": ["log_file_disabled_reason": .null]]) == nil)
        #expect(LogFileDisabledReason(configuration: [:]) == nil)
    }
}
