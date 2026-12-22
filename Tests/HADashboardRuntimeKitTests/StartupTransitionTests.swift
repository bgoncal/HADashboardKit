import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// What a change of the core's state means for what is shown of a startup: the table of the
/// frontend's `startupTransition` tests, then the states it does not name.
struct StartupTransitionTests {
    @Test func theTransitionsAreNamedAsTheFrontendNamesThem() {
        #expect(StartupTransition.allCases.map(\.rawValue) == ["show", "finish", "none"])
    }

    @Test(arguments: [
        (ServerCoreState?.none, ServerCoreState.notRunning, StartupTransition.show),
        (nil, .starting, .show),
        (nil, .running, .none),
        (.notRunning, .starting, .none),
        (.notRunning, .running, .finish),
        (.starting, .running, .finish),
        // Reconnected to a restarted core.
        (.running, .notRunning, .show),
        (.running, .running, .none),
    ])
    func goingFromOneStateToAnother(old: ServerCoreState?, new: ServerCoreState, expected: StartupTransition) {
        #expect(StartupTransition(from: old, to: new) == expected)
    }

    @Test(arguments: [
        (ServerCoreState.running, ServerCoreState.starting, StartupTransition.show),
        (.starting, .notRunning, .show),
        (.notRunning, .notRunning, .none),
        (.starting, .starting, .none),
        // A server on its way down is not starting, and one back from it has not just started.
        (.running, .stopping, .none),
        (.stopping, .finalWrite, .none),
        (.stopped, .running, .none),
        (.stopped, .notRunning, .show),
        (.unknown, .running, .none),
        (.running, .unknown, .none),
    ])
    func goingThroughTheOtherStates(old: ServerCoreState, new: ServerCoreState, expected: StartupTransition) {
        #expect(StartupTransition(from: old, to: new) == expected)
    }
}
