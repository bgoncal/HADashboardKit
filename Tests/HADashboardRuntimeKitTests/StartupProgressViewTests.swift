import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// What is shown of a startup, worked out as the frontend's `computeStartupProgress` does: the
/// cases of its `test/data/bootstrap_integrations.test.ts`, then what a server this version does
/// not fully know can send.
struct StartupProgressViewTests {
    private func progress(
        phase: BootstrapPhase = .setup,
        total: Int? = 40,
        done: Int = 10,
        failed: [String] = [],
        active: [String: Double] = [:]
    ) -> BootstrapProgress {
        BootstrapProgress(phase: phase, elapsed: 12.4, total: total, done: done, failed: failed, active: active)
    }

    @Test func isIndeterminateBeforeTheTotalIsKnown() {
        let view = StartupProgressView(progress: nil, coreState: .notRunning)

        #expect(view.phase == .preparing)
        #expect(view.percent == nil)
        #expect(view.total == nil)
        #expect(!view.finished)
    }

    @Test func listsConcurrentSetupsByElapsedTimeAndCountsFinishedIntegrations() {
        let view = StartupProgressView(
            progress: progress(active: ["hue": 2.1, "zwave_js": 8.5, "met": 0.4]),
            coreState: .notRunning
        )

        #expect(view.percent == 25)
        #expect(view.elapsed == 12.4)
        #expect(view.active.map(\.domain) == ["zwave_js", "hue", "met"])
    }

    @Test func isIndeterminateDuringWrapUpEvenWhenAllIntegrationsAreDone() {
        let view = StartupProgressView(progress: progress(phase: .wrapUp, done: 40), coreState: .notRunning)

        #expect(view.percent == nil)
        #expect(view.elapsed == 12.4)
        #expect(view.done == 40)
        #expect(!view.finished)
    }

    @Test func reportsFailedIntegrationsSeparatelyFromCompletion() {
        let view = StartupProgressView(
            progress: progress(phase: .wrapUp, total: 3, done: 3, failed: ["auth", "broken"]),
            coreState: .notRunning
        )

        #expect(view.done == 3)
        #expect(view.failed == ["auth", "broken"])
    }

    @Test func followsTheCoreStateWhenTheProgressMessageLagsBehind() {
        let view = StartupProgressView(progress: progress(phase: .wrapUp), coreState: .starting)

        #expect(view.phase == .starting)
        #expect(view.percent == nil)
        #expect(!view.finished)
    }

    @Test func isOnlyFinishedInTheRunningState() {
        #expect(!StartupProgressView(progress: progress(phase: .running), coreState: .starting).finished)

        let view = StartupProgressView(progress: progress(phase: .starting), coreState: .running)

        #expect(view.phase == .running)
        #expect(view.finished)
    }

    // MARK: Beyond the frontend's cases

    @Test func theWholeOfWhatIsShownIsWorkedOutFromAMessage() {
        let view = StartupProgressView(
            progress: BootstrapProgress(
                phase: .setup,
                elapsed: 12.4,
                total: 40,
                done: 10,
                failed: ["broken"],
                active: ["hue": 2.1, "zwave_js": 8.5]
            ),
            coreState: .notRunning
        )

        #expect(view == StartupProgressView(
            phase: .setup,
            percent: 25,
            done: 10,
            total: 40,
            elapsed: 12.4,
            active: [
                IntegrationSetupTime(domain: "zwave_js", seconds: 8.5),
                IntegrationSetupTime(domain: "hue", seconds: 2.1),
            ],
            failed: ["broken"],
            finished: false
        ))
    }

    @Test func aMessageAheadOfTheCoreStateIsBelieved() {
        // The core is not said to be starting yet, and the message already is past the setup.
        #expect(StartupProgressView(progress: progress(phase: .starting), coreState: .notRunning).phase == .starting)
        #expect(StartupProgressView(progress: progress(phase: .running), coreState: .starting).phase == .running)
    }

    @Test func theShareIsRoundedAndNeverPastTheWhole() {
        #expect(StartupProgressView(progress: progress(total: 3, done: 1), coreState: .notRunning).percent == 33)
        #expect(StartupProgressView(progress: progress(total: 3, done: 2), coreState: .notRunning).percent == 67)
        #expect(StartupProgressView(progress: progress(total: 8, done: 1), coreState: .notRunning).percent == 13)
        #expect(StartupProgressView(progress: progress(total: 40, done: 41), coreState: .notRunning).percent == 100)
    }

    @Test func thereIsNoShareOfNothingToSetUp() {
        #expect(StartupProgressView(progress: progress(total: 0, done: 0), coreState: .notRunning).percent == nil)
        #expect(StartupProgressView(progress: progress(total: nil, done: 4), coreState: .notRunning).percent == nil)
    }

    @Test func aPhaseThisVersionDoesNotKnowGivesWayToTheCoreState() {
        #expect(StartupProgressView(progress: progress(phase: .unknown), coreState: .notRunning).phase == .unknown)
        #expect(StartupProgressView(progress: progress(phase: .unknown), coreState: .starting).phase == .starting)
        #expect(StartupProgressView(progress: progress(phase: .unknown), coreState: .running).phase == .running)
    }

    @Test func setupsThatHaveTakenAsLongAreListedByDomain() {
        let view = StartupProgressView(
            progress: progress(active: ["zha": 1, "hue": 1, "met": 3]),
            coreState: .notRunning
        )

        #expect(view.active.map(\.domain) == ["met", "hue", "zha"])
    }

    @Test func aServerThatSaysNothingOfItsStartupIsShownByItsCoreState() {
        #expect(StartupProgressView(progress: nil, coreState: .starting) == StartupProgressView(phase: .starting))
        #expect(StartupProgressView(progress: nil, coreState: .running) == StartupProgressView(
            phase: .running,
            finished: true
        ))
        #expect(StartupProgressView(progress: nil, coreState: .unknown) == StartupProgressView(phase: .preparing))
    }
}
