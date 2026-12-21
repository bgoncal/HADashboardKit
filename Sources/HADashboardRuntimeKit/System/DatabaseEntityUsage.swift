import Foundation

/// The room an entity's states take in the database (`RecorderEntityUsage`).
public struct DatabaseEntityUsage: Identifiable, Equatable, Sendable {
    /// `nil` for the rows of no known entity.
    public var entityId: String?
    public var states: Int
    /// Its states and their attributes, in bytes; `nil` when the database cannot tell.
    public var bytes: Double?

    public var id: String {
        entityId ?? ""
    }

    public init(entityId: String?, states: Int, bytes: Double?) {
        self.entityId = entityId
        self.states = states
        self.bytes = bytes
    }

    init(value: HADashboardValue) {
        let states = value["states_bytes"]?.doubleValue
        let attributes = value["attributes_bytes"]?.doubleValue
        self.init(
            entityId: value["entity_id"]?.stringValue,
            states: value["states"]?.intValue ?? 0,
            bytes: states.map { $0 + (attributes ?? 0) } ?? attributes
        )
    }
}
