@testable import HADashboardRuntimeKit
import Testing

struct HumidifierActionTests {
    @Test func theActionsAreCoresOwn() {
        #expect(HumidifierAction.allCases.map(\.rawValue) == ["drying", "humidifying", "idle", "off", "unknown"])
    }

    @Test func anActionNotKnownYetIsUnknown() {
        #expect(HumidifierAction(value: "venting") == .unknown)
        #expect(HumidifierAction(value: nil) == nil)
    }

    @Test(arguments: [
        (HumidifierAction.drying, true), (.humidifying, true), (.idle, false), (.off, false), (.unknown, false),
    ])
    func onlyDryingAndHumidifyingAreWork(action: HumidifierAction, isWorking: Bool) {
        #expect(action.isWorking == isWorking)
    }
}
