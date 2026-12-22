import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// What a server says of its startup, read as it sends it: the names are the server's own, and a
/// message that leaves something out, or names what this version does not know, is still read.
struct BootstrapProgressTests {
    @Test func thePhasesAreSpelledAsTheServerSendsThem() {
        #expect(BootstrapPhase.allCases.map(\.rawValue) == [
            "preparing", "setup", "wrap_up", "starting", "running", "unknown",
        ])
    }

    @Test func aPhaseThisVersionDoesNotKnowIsUnknown() {
        #expect(BootstrapPhase(name: "wrap_up") == .wrapUp)
        #expect(BootstrapPhase(name: "stage_3") == .unknown)
        #expect(BootstrapPhase(name: "RUNNING") == .unknown)
        #expect(BootstrapPhase(name: nil) == .unknown)
    }

    @Test func thePhasesAreInTheOrderOfAStartup() {
        let ordered = BootstrapPhase.allCases.sorted { $0.order < $1.order }
        #expect(ordered == [.unknown, .preparing, .setup, .wrapUp, .starting, .running])
    }

    @Test func theCoresStatesAreSpelledAsTheServerSendsThem() {
        #expect(ServerCoreState.allCases.map(\.rawValue) == [
            "NOT_RUNNING", "STARTING", "RUNNING", "STOPPING", "FINAL_WRITE", "STOPPED", "unknown",
        ])
    }

    @Test func aStateThisVersionDoesNotKnowIsUnknown() {
        #expect(ServerCoreState(name: "NOT_RUNNING") == .notRunning)
        #expect(ServerCoreState(name: "running") == .unknown)
        #expect(ServerCoreState(name: "PAUSED") == .unknown)
        #expect(ServerCoreState(name: nil) == .unknown)
    }

    @Test func aMessageIsReadFieldByField() {
        let progress = BootstrapProgress(value: [
            "phase": "setup",
            "elapsed": 12.4,
            "integrations": ["total": 40, "done": 10, "failed": ["auth", "broken"]],
            "active": ["hue": 2.1, "zwave_js": 8.5],
        ])

        #expect(progress == BootstrapProgress(
            phase: .setup,
            elapsed: 12.4,
            total: 40,
            done: 10,
            failed: ["auth", "broken"],
            active: ["hue": 2.1, "zwave_js": 8.5]
        ))
    }

    @Test func theTotalIsUnknownWhileTheServerWorksItOut() {
        let progress = BootstrapProgress(value: [
            "phase": "preparing",
            "elapsed": 0,
            "integrations": ["total": .null, "done": 0, "failed": []],
            "active": [:],
        ])

        #expect(progress == BootstrapProgress(phase: .preparing))
        #expect(progress.total == nil)
    }

    @Test func whatAMessageLeavesOutIsTakenAsNothing() {
        #expect(BootstrapProgress(value: [:]) == BootstrapProgress(phase: .unknown))
        #expect(BootstrapProgress(value: .null) == BootstrapProgress(phase: .unknown))
        #expect(BootstrapProgress(value: ["phase": "wrap_up", "integrations": ["done": 3]]) == BootstrapProgress(
            phase: .wrapUp,
            done: 3
        ))
    }

    @Test func whatIsNotWhatItShouldBeIsLeftOut() {
        let progress = BootstrapProgress(value: [
            "phase": 3,
            "elapsed": "soon",
            "integrations": ["total": "many", "done": 2.5, "failed": [1, "broken", .null]],
            "active": ["hue": 2.1, "met": "long", "zha": .null],
        ])

        #expect(progress == BootstrapProgress(phase: .unknown, failed: ["1", "broken"], active: ["hue": 2.1]))
    }
}
