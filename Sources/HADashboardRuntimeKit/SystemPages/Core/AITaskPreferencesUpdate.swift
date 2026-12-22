import Foundation

/// A change to the AI tasks' preferences (`Partial<AITaskPreferences>` of
/// `ai_task/preferences/set`): the entity picked for each task that changed, `nil` for none.
public struct AITaskPreferencesUpdate: Equatable, Sendable {
    /// The tasks that changed, with the entity now picked for each.
    public var entities: [AITaskPreference: String?]

    public init(entities: [AITaskPreference: String?] = [:]) {
        self.entities = entities
    }

    public var isEmpty: Bool {
        entities.isEmpty
    }

    /// The fields `ai_task/preferences/set` is sent with.
    public var value: HADashboardValue {
        .object(Dictionary(uniqueKeysWithValues: entities.map { task, entityId in
            (task.rawValue, entityId.map(HADashboardValue.string) ?? .null)
        }))
    }
}
