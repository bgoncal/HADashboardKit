import Foundation

/// A task an AI task entity is picked for (`EntityPreferenceKey` of `ai-task-pref.ts`), by the
/// preference's key, with the feature an entity needs to be offered for it
/// (`AITaskEntityFeature`).
public enum AITaskPreference: String, CaseIterable, Sendable {
    case genData = "gen_data_entity_id"
    case genImage = "gen_image_entity_id"
    case evaluate = "evaluate_entity_id"

    /// The bit of `supported_features` an entity needs: `GENERATE_DATA`, `GENERATE_IMAGE`,
    /// `EVALUATE`.
    public var requiredFeature: Int {
        switch self {
        case .genData: 1
        case .genImage: 4
        case .evaluate: 8
        }
    }

    /// Whether an entity can be picked for the task: an `ai_task` entity with the feature.
    public func offers(entityId: String, supportedFeatures: Int) -> Bool {
        entityId.hasPrefix("ai_task.") && supportedFeatures & requiredFeature != 0
    }
}
