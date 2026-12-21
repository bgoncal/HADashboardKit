@testable import HADashboardUIKit
import Testing

/// A view whose server has yet to answer is drawn without colour, and with all of it once the
/// server has. (A picture cannot hold this: the test renderer does not draw colour filters.)
struct DashboardViewScreenTests {
    @Test func aViewAwaitingTheServerHasNoColour() {
        #expect(DashboardViewScreen.saturation(whileWaitingFor: "Connecting…") == 0)
    }

    @Test func aViewTheServerAnsweredForHasItsColours() {
        #expect(DashboardViewScreen.saturation(whileWaitingFor: nil) == 1)
    }
}
