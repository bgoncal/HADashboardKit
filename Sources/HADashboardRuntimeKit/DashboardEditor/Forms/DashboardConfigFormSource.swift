import HADashboardKit
import HAKit

/// What a visual editor is made from: the configuration as it is written, what the app knows of the
/// house, and what the editor around it says (the entity of the tile a feature belongs to).
@MainActor
public struct DashboardConfigFormSource {
    public let config: [String: HADashboardValue]
    public let context: DashboardContext
    public let surroundings: [String: HADashboardValue]
    /// What the recorder keeps of the statistics the configuration names, once it has been read.
    public let statistics: [String: DashboardStatisticMetadata]

    public init(
        config: [String: HADashboardValue],
        context: DashboardContext,
        surroundings: [String: HADashboardValue] = [:],
        statistics: [String: DashboardStatisticMetadata] = [:]
    ) {
        self.config = config
        self.context = context
        self.surroundings = surroundings
        self.statistics = statistics
    }

    subscript(key: String) -> HADashboardValue? {
        guard let value = config[key], !value.isNull else {
            return nil
        }
        return value
    }

    func string(_ key: String) -> String? {
        self[key]?.stringValue
    }

    func has(_ key: String) -> Bool {
        self[key] != nil
    }

    func flag(_ key: String) -> Bool {
        self[key]?.boolValue == true
    }

    /// The entity the configuration names under its own key.
    var entityId: String? {
        string("entity").flatMap { $0.isEmpty ? nil : $0 }
    }

    var entity: HAEntity? {
        entityId.flatMap(context.states.entity)
    }

    var domain: Domain? {
        Self.domain(of: entityId)
    }

    /// The entity of the card a feature belongs to.
    var surroundingEntity: HAEntity? {
        surroundings["entity_id"]?.stringValue.flatMap(context.states.entity)
    }

    /// The entities of a list whose items are ids or mappings with one.
    func entityIds(_ key: String = "entities") -> [String] {
        (self[key]?.arrayValue ?? []).compactMap(Self.entityId(of:))
    }

    var words: DashboardFrontendWords {
        context.strings.form.words
    }

    nonisolated static func entityId(of item: HADashboardValue) -> String? {
        switch item {
        case let .string(entityId): entityId
        case .object: item["entity"]?.stringValue
        default: nil
        }
    }

    nonisolated static func domain(of entityId: String?) -> Domain? {
        entityId?.split(separator: ".").first.flatMap { Domain(rawValue: String($0)) }
    }
}
