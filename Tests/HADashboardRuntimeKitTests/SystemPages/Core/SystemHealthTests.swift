import Foundation
import HADashboardRuntimeKit
import Testing

/// The system information's models, against `data/system_health.ts`, `dialog-system-information.ts`
/// and `integrations-startup-time.ts`.
@Suite
struct SystemHealthTests {
    @Test
    func vocabularies() {
        #expect(SystemHealthEventKind.allCases.map(\.rawValue) == ["initial", "update", "finish", "unknown"])
        #expect(SystemHealthValueKind.allCases.map(\.rawValue) == ["date", "failed", "pending", "unknown"])
    }

    @Test
    func theTranslationsRequest() {
        let call = SystemPagesServerRequest.systemHealthTranslations(language: "nl").call
        #expect(call == .read("frontend/get_translations", ["language": "nl", "category": "system_health"]))
    }

    @Test
    func buildsUpAsTheChecksEnd() {
        var info = SystemHealthInfo()
        let result1 = info.apply([
            "type": "initial",
            "data": [
                "recorder": ["info": ["estimated_db_size": "412.50 MiB"]],
                "homeassistant": ["info": ["timezone": "Europe/Amsterdam", "version": "core-2026.12.3", "dev": false]],
                "cloud": [
                    "manage_url": "/config/cloud",
                    "info": [
                        "can_reach_cloud": ["type": "pending"],
                        "expires": ["type": "date", "value": "2027-01-01T00:00:00+00:00"],
                    ],
                ],
            ],
        ])
        #expect(!result1)
        #expect(info.sortedDomains == ["homeassistant", "cloud", "recorder"])
        #expect(info.sortedKeys(of: "homeassistant") == ["version", "dev", "timezone"])
        #expect(info.sortedKeys(of: "cloud") == ["can_reach_cloud", "expires"])
        #expect(info.domains["homeassistant"]?.info["dev"] == .text("false"))
        #expect(info.domains["cloud"]?.manageURL == "/config/cloud")
        #expect(info.domains["cloud"]?.info["can_reach_cloud"] == .pending)
        #expect(info.domains["cloud"]?.info["expires"] == .date(Date(timeIntervalSince1970: 1_798_761_600)))
        let ended: HADashboardValue = [
            "type": "update", "domain": "cloud", "key": "can_reach_cloud", "success": true, "data": "ok",
        ]
        let result2 = info.apply(ended)
        #expect(!result2)
        #expect(info.domains["cloud"]?.info["can_reach_cloud"] == .text("ok"))
        let result3 = info.apply([
            "type": "update",
            "domain": "cloud",
            "key": "can_reach_cloud",
            "success": false,
            "error": ["type": "failed", "error": "unreachable", "more_info": "https://example.com"],
        ])
        #expect(!result3)
        #expect(info.domains["cloud"]?.info["can_reach_cloud"]
            == .failed(error: "unreachable", moreInfo: "https://example.com"))
        let result4 = info.apply(["type": "something_new"])
        #expect(!result4)
        let result5 = info.apply(["type": "finish"])
        #expect(result5)
    }

    @Test
    func theReportForGitHub() {
        var info = SystemHealthInfo()
        _ = info.apply([
            "type": "initial",
            "data": [
                "homeassistant": ["info": ["version": "core-2026.12.3"]],
                "cloud": ["info": ["logged_in": false, "relayer": ["type": "failed", "error": "unreachable"]]],
            ],
        ])
        let report = info.report(
            integrationName: { $0 == "cloud" ? "Home Assistant Cloud" : $0 },
            formatDate: { _ in "" }
        )
        #expect(report == """
        ## System Information

        version | core-2026.12.3
        -- | --

        <details><summary>Home Assistant Cloud</summary>

        logged_in | false
        -- | --
        relayer | failed to load: unreachable
        </details>
        """)
    }

    @Test
    func startupTimesSlowestFirst() {
        let times = IntegrationStartupTime.list(from: [
            ["domain": "sun", "seconds": 0.02],
            ["domain": "zha", "seconds": 12.431],
            ["domain": "abc"],
            ["domain": "hue", "seconds": 3.2],
            ["seconds": 1],
        ])
        #expect(times.map(\.domain) == ["zha", "hue", "sun", "abc"])
        #expect(times.first?.text == "12.43 s")
        #expect(times.last?.text == nil)
        let manifests: HADashboardValue = [
            ["domain": "zha", "is_built_in": true],
            ["domain": "hue", "is_built_in": false, "documentation": "https://example.com/hue"],
            ["domain": "sun", "is_built_in": false],
        ]
        let builtIn = times[0].documentationURL(manifests: manifests, version: "2026.12.3")
        #expect(builtIn?.hasSuffix("/integrations/zha") == true)
        #expect(times[1].documentationURL(manifests: manifests, version: nil) == "https://example.com/hue")
        #expect(times[2].documentationURL(manifests: manifests, version: nil) == nil)
        #expect(times[3].documentationURL(manifests: manifests, version: nil) == nil)
    }

    @Test
    func whatTheSupervisorFindsWrong() {
        let resolution = SupervisorResolution(value: ["unhealthy": ["docker"], "unsupported": ["software", "os"]])
        #expect(resolution.unhealthy == ["docker"])
        #expect(resolution.unsupported == ["software", "os"])
        #expect(SupervisorResolution.documentationURL(reason: "docker", isUnhealthy: true, version: nil)
            .hasSuffix("/more-info/unhealthy/docker"))
        #expect(SupervisorResolution.documentationURL(reason: "privileged", isUnhealthy: true, version: nil)
            .hasSuffix("/more-info/unsupported/privileged"))
        #expect(SupervisorResolution.documentationURL(reason: "os", isUnhealthy: false, version: nil)
            .hasSuffix("/more-info/unsupported/os"))
    }
}
