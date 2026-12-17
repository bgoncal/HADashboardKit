import Foundation

/// An entity on a graph: its line, and what the line is called. `GraphEntityConfig` in the
/// frontend.
public struct HADashboardGraphEntity: Equatable, Sendable {
    public let entity: String
    public let name: HADashboardEntityContent?
    public let color: String?

    public init?(value: HADashboardValue) {
        let value: HADashboardValue = value.stringValue.map { ["entity": .string($0)] } ?? value
        guard let entity = value["entity"]?.stringValue else {
            return nil
        }
        self.entity = entity
        self.name = HADashboardEntityContent(name: value["name"])
        self.color = value["color"]?.stringValue
    }

    /// Reads a list whose entries are each a mapping or the bare id of an entity.
    static func list(from value: HADashboardValue?) -> [HADashboardGraphEntity] {
        (value?.arrayValue ?? []).compactMap(HADashboardGraphEntity.init(value:))
    }
}
