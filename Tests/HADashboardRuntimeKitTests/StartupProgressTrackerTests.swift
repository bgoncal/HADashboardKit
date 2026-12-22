import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// What is said of a server's startup and when, as the frontend's `disconnect-toast-mixin` drives
/// its startup toast.
struct StartupProgressTrackerTests {
    private let settingUp = BootstrapProgress(phase: .setup, elapsed: 12.4, total: 40, done: 10)
    private let started = BootstrapProgress(phase: .running, elapsed: 34.6, total: 40, done: 40)
    private let startedWithFailures = BootstrapProgress(
        phase: .running,
        elapsed: 34.6,
        total: 40,
        done: 40,
        failed: ["auth", "broken"]
    )

    @Test func aServerThatRunsWhenTheAppConnectsIsNotSpokenOf() {
        var tracker = StartupProgressTracker()

        tracker.coreStateChanged(to: .running)

        #expect(tracker.notice == nil)
        #expect(tracker.subscription == nil)
        #expect(tracker.coreState == .running)
    }

    @Test func aServerThatIsStartingIsSaidToBeAndItsProgressFollowed() {
        var tracker = StartupProgressTracker()

        tracker.coreStateChanged(to: .notRunning)

        #expect(tracker.notice == .starting)
        #expect(tracker.subscription == 1)

        // Still the same startup: nothing is started again.
        tracker.coreStateChanged(to: .starting)
        tracker.received(settingUp)

        #expect(tracker.notice == .starting)
        #expect(tracker.subscription == 1)
        #expect(tracker.progress == settingUp)
    }

    @Test func itHasStartedOnceItRunsAndItsLastProgressIsIn() {
        var tracker = StartupProgressTracker()
        tracker.coreStateChanged(to: .notRunning)
        tracker.received(started)

        tracker.coreStateChanged(to: .running)

        #expect(tracker.notice == .started(issues: 0))
        #expect(tracker.subscription == nil)
    }

    @Test func theLastProgressIsWaitedForWhenTheCoreRunsBeforeItArrives() {
        var tracker = StartupProgressTracker()
        tracker.coreStateChanged(to: .notRunning)
        tracker.received(settingUp)

        tracker.coreStateChanged(to: .running)

        // The failures come with the last message: nothing is said to have started before it.
        #expect(tracker.notice == .starting)
        #expect(tracker.subscription == 1)

        tracker.received(BootstrapProgress(phase: .starting, elapsed: 30, total: 40, done: 40))
        #expect(tracker.notice == .starting)

        tracker.received(startedWithFailures)

        #expect(tracker.notice == .started(issues: 2))
        #expect(tracker.subscription == nil)
    }

    @Test func aNoticeIsSaidForLongerWhenSomethingFailed() {
        #expect(StartupNotice.starting.duration == nil)
        #expect(StartupNotice.started(issues: 0).duration == 5)
        #expect(StartupNotice.started(issues: 1).duration == 10)
    }

    @Test func aDismissedNoticeStaysAwayAndWhatFailedIsStillSaidOnceStarted() {
        var tracker = StartupProgressTracker()
        tracker.coreStateChanged(to: .notRunning)

        tracker.noticeDismissed()

        #expect(tracker.notice == nil)
        // Still followed, for what is said once it has started.
        #expect(tracker.subscription == 1)

        tracker.coreStateChanged(to: .starting)
        tracker.received(settingUp)
        #expect(tracker.notice == nil)

        tracker.received(startedWithFailures)
        tracker.coreStateChanged(to: .running)

        #expect(tracker.notice == .started(issues: 2))

        tracker.noticeDismissed()
        #expect(tracker.notice == nil)
    }

    @Test func nothingIsSaidOverTheDetailsAndTheNoticeIsBackOnceTheyClose() {
        var tracker = StartupProgressTracker(isAdmin: true)
        tracker.coreStateChanged(to: .notRunning)

        tracker.detailsOpened()
        #expect(tracker.notice == nil)
        #expect(tracker.subscription == 1)

        tracker.detailsClosed()
        #expect(tracker.notice == .starting)
    }

    @Test func aStartupThatEndsUnderTheDetailsIsNotSaidToHaveStarted() {
        var tracker = StartupProgressTracker(isAdmin: true)
        tracker.coreStateChanged(to: .notRunning)
        tracker.detailsOpened()

        tracker.received(startedWithFailures)
        tracker.coreStateChanged(to: .running)

        // The details say it themselves.
        #expect(tracker.notice == nil)
        #expect(tracker.subscription == nil)

        tracker.detailsClosed()
        #expect(tracker.notice == nil)
    }

    @Test func theDetailsOpenedFromTheNoticeThatItStartedLeaveNothingBehind() {
        var tracker = StartupProgressTracker(isAdmin: true)
        tracker.coreStateChanged(to: .notRunning)
        tracker.received(started)
        tracker.coreStateChanged(to: .running)

        tracker.detailsOpened()
        #expect(tracker.notice == nil)

        tracker.detailsClosed()
        #expect(tracker.notice == nil)
    }

    @Test func aServerThatRestartsIsFollowedAfresh() {
        var tracker = StartupProgressTracker()
        tracker.coreStateChanged(to: .notRunning)
        tracker.received(startedWithFailures)
        tracker.coreStateChanged(to: .running)
        tracker.noticeDismissed()

        // Reconnected to a restarted core.
        tracker.coreStateChanged(to: .notRunning)

        #expect(tracker.notice == .starting)
        #expect(tracker.subscription == 2)
        #expect(tracker.progress == nil)

        tracker.received(started)
        tracker.coreStateChanged(to: .running)

        // What failed the time before is not counted again.
        #expect(tracker.notice == .started(issues: 0))
    }

    @Test func aRestartBeforeTheLastProgressDropsTheWaitForIt() {
        var tracker = StartupProgressTracker()
        tracker.coreStateChanged(to: .notRunning)
        tracker.coreStateChanged(to: .running)
        #expect(tracker.notice == .starting)

        tracker.coreStateChanged(to: .notRunning)
        tracker.received(startedWithFailures)

        // The core of this startup does not run yet.
        #expect(tracker.notice == .starting)
        #expect(tracker.subscription == 2)
    }

    @Test func aServerFromBeforeItToldOfItsStartupHasStartedOnceItRuns() {
        var tracker = StartupProgressTracker()
        tracker.coreStateChanged(to: .notRunning)
        #expect(tracker.notice == .starting)

        tracker.subscriptionRefused()
        #expect(tracker.notice == .starting)

        tracker.coreStateChanged(to: .running)

        #expect(tracker.notice == .started(issues: 0))
        #expect(tracker.subscription == nil)
    }

    @Test func aRefusalThatArrivesOnceTheCoreRunsEndsTheWait() {
        var tracker = StartupProgressTracker()
        tracker.coreStateChanged(to: .starting)
        tracker.coreStateChanged(to: .running)
        #expect(tracker.notice == .starting)

        tracker.subscriptionRefused()

        #expect(tracker.notice == .started(issues: 0))
    }

    @Test func whatArrivesWhenNothingIsFollowedIsLeftAside() {
        var tracker = StartupProgressTracker()
        tracker.coreStateChanged(to: .running)

        tracker.received(startedWithFailures)
        tracker.subscriptionRefused()

        #expect(tracker.progress == nil)
        #expect(tracker.notice == nil)
    }

    @Test func onlyWhoAdministersTheServerIsOfferedTheDetails() {
        #expect(!StartupProgressTracker().offersDetails)
        #expect(StartupProgressTracker(isAdmin: true).offersDetails)

        var tracker = StartupProgressTracker()
        tracker.isAdmin = true
        #expect(tracker.offersDetails)
    }
}
