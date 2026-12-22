import Foundation
import HAKit

public extension AutomationsLiveState {
    /// What an entity's state says of it.
    init(entity: HAEntity) {
        self.init(state: entity.state, lastTriggered: entity.attributes["last_triggered"] as? String)
    }
}
