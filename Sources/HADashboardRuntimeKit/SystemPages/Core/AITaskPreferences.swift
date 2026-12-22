import Foundation

/// Which AI task entities Home Assistant uses for what (`AITaskPreferences` of
/// `ai_task/preferences/get`).
public struct AITaskPreferences: Equatable, Sendable {
    public var genDataEntityId: String?
    public var genImageEntityId: String?
    public var evaluateEntityId: String?
    public var allowAutomaticEvaluation: Bool

    public init(
        genDataEntityId: String? = nil,
        genImageEntityId: String? = nil,
        evaluateEntityId: String? = nil,
        allowAutomaticEvaluation: Bool = false
    ) {
        self.genDataEntityId = genDataEntityId
        self.genImageEntityId = genImageEntityId
        self.evaluateEntityId = evaluateEntityId
        self.allowAutomaticEvaluation = allowAutomaticEvaluation
    }

    public init(value: HADashboardValue) {
        self.init(
            genDataEntityId: value["gen_data_entity_id"]?.stringValue,
            genImageEntityId: value["gen_image_entity_id"]?.stringValue,
            evaluateEntityId: value["evaluate_entity_id"]?.stringValue,
            allowAutomaticEvaluation: value["allow_automatic_evaluation"]?.boolValue ?? false
        )
    }

    public subscript(task: AITaskPreference) -> String? {
        get {
            switch task {
            case .genData: genDataEntityId
            case .genImage: genImageEntityId
            case .evaluate: evaluateEntityId
            }
        }
        set {
            switch task {
            case .genData: genDataEntityId = newValue
            case .genImage: genImageEntityId = newValue
            case .evaluate: evaluateEntityId = newValue
            }
        }
    }
}
