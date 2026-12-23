import HADashboardKit

/// What the row of a condition says of it.
@MainActor
public struct DashboardConditionSummary {
    private let context: DashboardContext
    private let elements: AutomationsElementStrings
    /// The entity meant by a condition that names none.
    private let entityId: String?

    public init(context: DashboardContext, elements: AutomationsElementStrings, entityId: String? = nil) {
        self.context = context
        self.elements = elements
        self.entityId = entityId
    }

    private var words: DashboardFrontendWords { context.strings.form.words }

    public func text(_ condition: HADashboardValue, isFilter: Bool = false) -> String {
        if let alias = condition["alias"]?.stringValue, !alias.isEmpty {
            return alias
        }
        let type = DashboardConditionType(condition)
        guard let config = condition.objectValue else {
            return type.label(words)
        }
        switch type {
        case .state, .numericState:
            let core = DashboardConditionConversion.core(config, entityId: entityId)
            let named = core["entity_id"]?.stringArrayValue?.first?.isEmpty == false
                || core["conditions"]?.arrayValue?.first?["entity_id"]?.stringValue?.isEmpty == false
            guard !isFilter, named else {
                return type.label(words)
            }
            return context.automationDescriber(elements).describe(.object(core), kind: .condition)
        case .template, .sun, .zone, .and, .not, .or:
            return context.automationDescriber(elements).describe(condition, kind: .condition)
        case .time:
            var time = config
            time["weekday"] = time.removeValue(forKey: "weekdays")
            return context.automationDescriber(elements).describe(.object(time), kind: .condition)
        case .unknown:
            return condition["condition"]?.stringValue ?? type.label(words)
        case .location, .screen, .user, .device, .viewColumns:
            return type.label(words)
        }
    }
}
