import Foundation

public extension DashboardContext {
    /// Sends a change to a to-do list and makes it felt: ticking an item off, adding one, saving
    /// one and removing one are all taps that act, on the list's card as on its page.
    func changeTodoList(_ call: HADashboardServiceCall) {
        feedback(.tap)
        perform(.performAction(call))
    }
}
