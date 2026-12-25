import Foundation
@testable import HADashboardRuntimeKit
import HAKit
import Testing

/// The automations', scripts' and scenes' lists read the states as they are, and say when each
/// last ran the way the frontend's lists do.
struct AutomationsLiveStateTests {
    private let registries = ConfigRegistries(entities: [
        ConfigEntity(entityId: "automation.morning", platform: "automation"),
    ])

    /// What a host with a server hands the pages: every attribute but the strategies' is gone, and
    /// the states are as old as the dashboard.
    private let snapshot = HomeAssistantSnapshot(states: [
        DashboardEntityState(entityId: "automation.morning", state: "on"),
        DashboardEntityState(entityId: "script.goodnight", state: "off"),
        DashboardEntityState(entityId: "scene.dinner", state: "unknown"),
    ])

    private let live = [
        "automation.morning": AutomationsLiveState(state: "off", lastTriggered: "2026-06-01T08:00:00.123456+00:00"),
        "script.goodnight": AutomationsLiveState(state: "off", lastTriggered: "2026-06-01T08:00:00+00:00"),
        "scene.dinner": AutomationsLiveState(state: "2026-06-01T08:00:00+00:00"),
    ]

    @Test func theSnapshotKeepsNoLastTriggered() {
        #expect(!StrategyStateAttribute.allCases.map(\.rawValue).contains("last_triggered"))
    }

    @Test func aRowSaysWhenItLastRanAndWhetherItIsOnFromTheLiveStates() {
        let automations = AutomationsTable(
            kind: .automation, registries: registries, hass: snapshot, live: { live[$0] }, name: { $0 }
        )
        #expect(automations.rows.map(\.lastTriggered) == [Date(timeIntervalSince1970: 1_780_300_800.123)])
        #expect(automations.rows.map(\.isEnabled) == [false])
        let scripts = AutomationsTable(
            kind: .script, registries: registries, hass: snapshot, live: { live[$0] }, name: { $0 }
        )
        #expect(scripts.rows.map(\.lastTriggered) == [Date(timeIntervalSince1970: 1_780_300_800)])
        let scenes = AutomationsTable(
            kind: .scene, registries: registries, hass: snapshot, live: { live[$0] }, name: { $0 }
        )
        #expect(scenes.rows.map(\.lastTriggered) == [Date(timeIntervalSince1970: 1_780_300_800)])
        // Without the live states the snapshot is all there is, and it does not say.
        let blind = AutomationsTable(kind: .automation, registries: registries, hass: snapshot) { $0 }
        #expect(blind.rows.map(\.lastTriggered) == [nil])
        #expect(blind.rows.map(\.isEnabled) == [true])
        // An entity the live states do not have yet is read from the snapshot.
        let partial = AutomationsTable(
            kind: .automation, registries: registries, hass: snapshot, live: { _ in nil }, name: { $0 }
        )
        #expect(partial.rows.map(\.isEnabled) == [true])
    }

    @Test func aRowFollowsItsEntitysStateAfterTheTableWasBuilt() {
        let listed = AutomationsTableRow(
            entityId: "automation.morning", name: "Morning", areaName: "Kitchen",
            categoryId: "lighting", labelIds: ["a"], isEnabled: true
        )
        let ran = AutomationsLiveState(state: "off", lastTriggered: "2026-06-01T08:00:00+00:00")
        #expect(listed.following(ran, of: .automation) == AutomationsTableRow(
            entityId: "automation.morning", name: "Morning", areaName: "Kitchen",
            categoryId: "lighting", labelIds: ["a"],
            lastTriggered: Date(timeIntervalSince1970: 1_780_300_800), isEnabled: false
        ))
        // Without a state it stays as the table has it.
        #expect(listed.following(nil, of: .automation) == listed)
        #expect(listed.following(AutomationsLiveState(state: "unavailable"), of: .automation).isUnavailable)
    }

    @Test func onlyAnAutomationCanBeOff() {
        let off = AutomationsLiveState(state: "off")
        #expect(!off.isEnabled(of: .automation))
        #expect(off.isEnabled(of: .script))
        #expect(off.isEnabled(of: .scene))
        #expect(AutomationsLiveState(state: "on").isEnabled(of: .automation))
        #expect(!off.isUnavailable)
        #expect(AutomationsLiveState(state: "unavailable").isUnavailable)
    }

    @Test func anEntitysStateSaysWhenItLastRan() throws {
        let entity = try HAEntity(
            entityId: "automation.morning",
            state: "on",
            lastChanged: Date(timeIntervalSince1970: 0),
            lastUpdated: Date(timeIntervalSince1970: 0),
            attributes: ["last_triggered": "2026-06-01T08:00:00+00:00", "id": "1"],
            context: .init(id: "a", userId: nil, parentId: nil)
        )
        let state = AutomationsLiveState(entity: entity)
        #expect(state == AutomationsLiveState(state: "on", lastTriggered: "2026-06-01T08:00:00+00:00"))
        #expect(state.lastRun(of: .automation) == Date(timeIntervalSince1970: 1_780_300_800))
        #expect(state.lastRun(of: .script) == Date(timeIntervalSince1970: 1_780_300_800))
        #expect(state.lastRun(of: .scene) == nil)
        #expect(AutomationsLiveState(state: "unknown").lastRun(of: .scene) == nil)
        #expect(AutomationsLiveState(state: "on").lastRun(of: .automation) == nil)
    }

    @Test func theLastRunIsSaidAsHowLongAgoForThreeDaysThenAsItsDate() {
        let presenter = DashboardEntityPresenter(
            hass: HomeAssistantSnapshot(),
            strings: DashboardStrings(),
            describer: DashboardEntityDescriber(),
            wording: DashboardWording(
                userData: ["language": "en", "time_format": "24", "time_zone": "server"],
                timeZone: "UTC"
            )
        )
        let now = Date(timeIntervalSince1970: 1_780_300_800) // 2026-06-01 08:00 UTC
        func text(_ secondsAgo: TimeInterval?) -> String {
            AutomationsLastRun.text(
                secondsAgo.map { now.addingTimeInterval(-$0) },
                now: now, presenter: presenter, never: "Never"
            )
        }
        #expect(text(nil) == "Never")
        #expect(text(2 * 3600) == "2 hours ago")
        #expect(text(86400) == "yesterday")
        #expect(text(3 * 86400 + 3600) == "3 days ago")
        #expect(text(4 * 86400) == "May 28, 08:00")
        #expect(text(200 * 86400) == "Nov 13, 2025, 08:00")
    }
}
