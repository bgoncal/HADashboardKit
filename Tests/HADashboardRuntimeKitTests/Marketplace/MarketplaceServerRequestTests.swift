@testable import HADashboardRuntimeKit
import Testing

struct MarketplaceServerRequestTests {
    private static let changes: [MarketplaceServerRequest] = [
        .acceptWarning, .connectGitHub, .add(address: "a/b", type: .theme), .remove(id: "1"),
        .dismissNew(types: [.theme]), .dismissNewRepository(id: "1"),
        .install(id: "1", version: "1.0.0", confirmsReplacingBuiltIn: false), .uninstall(id: "1"),
        .setPreReleases(id: "1", isIncluded: true), .refresh(id: "1"),
    ]
    private static let reads: [MarketplaceServerRequest] = [
        .info, .repositories, .detect(address: "a/b"), .repository(id: "1"), .releases(id: "1"),
    ]

    @Test func sendsTheFrontendsFields() {
        func message(_ request: MarketplaceServerRequest) -> HADashboardValue { request.webSocketMessage }

        #expect(message(.info) == ["type": "marketplace/info"])
        #expect(message(.acceptWarning) == ["type": "marketplace/warning/accept"])
        #expect(message(.connectGitHub) == ["type": "marketplace/github/connect"])
        #expect(message(.repositories) == ["type": "marketplace/repositories/list"])
        #expect(message(.detect(address: "https://github.com/a/b"))
            == ["type": "marketplace/repositories/detect", "repository": "https://github.com/a/b"])
        #expect(message(.add(address: "a/b", type: .plugin))
            == ["type": "marketplace/repositories/add", "repository": "a/b", "category": "plugin"])
        #expect(message(.remove(id: "1")) == ["type": "marketplace/repositories/remove", "repository": "1"])
        #expect(message(.dismissNew(types: [.integration, .theme]))
            == ["type": "marketplace/repositories/clear_new", "categories": ["integration", "theme"]])
        #expect(message(.dismissNewRepository(id: "1"))
            == ["type": "marketplace/repositories/clear_new", "repository": "1"])
        #expect(message(.repository(id: "1")) == ["type": "marketplace/repository/info", "repository_id": "1"])
        #expect(message(.releases(id: "1")) == ["type": "marketplace/repository/releases", "repository_id": "1"])
        #expect(message(.uninstall(id: "1")) == ["type": "marketplace/repository/uninstall", "repository": "1"])
        #expect(message(.setPreReleases(id: "1", isIncluded: false))
            == ["type": "marketplace/repository/beta", "repository": "1", "show_beta": false])
        #expect(message(.refresh(id: "1")) == ["type": "marketplace/repository/refresh", "repository": "1"])
    }

    @Test func onlyConfirmsReplacingABuiltInIntegrationOnceAccepted() {
        #expect(MarketplaceServerRequest.install(id: "1", version: "2.0.0", confirmsReplacingBuiltIn: false)
            .webSocketMessage
            == ["type": "marketplace/repository/install", "repository": "1", "version": "2.0.0"])
        #expect(MarketplaceServerRequest.install(id: "1", version: nil, confirmsReplacingBuiltIn: true)
            .webSocketMessage
            == ["type": "marketplace/repository/install", "repository": "1", "confirm_replace_built_in": true])
    }

    @Test func tellsWhatChangesAndWhatDeletes() {
        for request in Self.changes {
            #expect(request.changesServer, "\(request)")
        }
        for request in Self.reads {
            #expect(!request.changesServer, "\(request)")
        }
        #expect((Self.changes + Self.reads).filter(\.isDestructive) == [.remove(id: "1"), .uninstall(id: "1")])
    }

    @Test func readsTheAnswers() {
        #expect(MarketplaceServerRequest.flowId(from: ["flow_id": "abc"]) == "abc")
        #expect(MarketplaceServerRequest.flowId(from: ["flow_id": ""]) == nil)
        #expect(MarketplaceServerRequest.detectedTypes(from: ["categories": ["plugin", "other"]]) == [.plugin])
    }

    @Test func listensToTheSignals() {
        #expect(MarketplaceServerSubscription.repository.webSocketMessage
            == ["type": "marketplace/subscribe", "signal": "marketplace_repository"])
        #expect(MarketplaceServerSubscription.installProgress.webSocketMessage
            == ["type": "marketplace/subscribe", "signal": "marketplace_repository_install_progress"])
        #expect(MarketplaceServerSubscription.changes == [.config, .status, .stage, .repository])
        #expect(MarketplaceServerSubscription.changes.map(\.refreshed) == [.info, .info, .info, .repositories])
        #expect(MarketplaceServerSubscription.configEntries.webSocketMessage == ["type": "config_entries/subscribe"])
        #expect(MarketplaceServerSubscription.configEntries.signal == nil)
        #expect(MarketplaceServerSubscription.configEntries.refreshed == nil)
    }
}
