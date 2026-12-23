import Foundation

/// The options of a selector for what a line about an entity says: the frontend's
/// `UiEntityContentSelector`.
public struct HADashboardEntityContentSelector: Equatable, Sendable {
    public let entityId: String?
    /// The kinds of piece offered.
    public let kinds: [HADashboardEntityContentKind]
    /// What the line says when nothing is set.
    public let defaultContent: HADashboardEntityContentDefault?

    public init(
        entityId: String? = nil,
        kinds: [HADashboardEntityContentKind] = HADashboardEntityContentKind.offered,
        defaultContent: HADashboardEntityContentDefault? = nil
    ) {
        self.entityId = entityId
        self.kinds = kinds
        self.defaultContent = defaultContent
    }

    init(_ value: HADashboardValue) {
        self.init(
            entityId: value["entity_id"]?.stringValue,
            kinds: value["types"]?.stringArrayValue?
                .map { HADashboardEntityContentKind(rawValue: $0) ?? .unknown } ?? HADashboardEntityContentKind.offered,
            defaultContent: value["default_content"]?.stringValue
                .map { HADashboardEntityContentDefault(rawValue: $0) ?? .unknown }
        )
    }
}
