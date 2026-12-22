import Foundation

/// An entity the entity id format page shows the format on (`EntityIdExample`): what each part
/// of its id would be.
public struct EntityIdExample: Equatable, Sendable {
    public var name: String
    public var parts: [EntityIdPart: String]

    public init(name: String, parts: [EntityIdPart: String]) {
        self.name = name
        self.parts = parts
    }

    /// The domain the examples' ids are written with (`EXAMPLE_DOMAIN`).
    public static let domain = "sensor"

    /// The name a format makes of the example, which the server then writes as an id (`slugify`):
    /// the parts the example has, in the format's order, a space between them.
    public func fullName(format: [EntityIdPart]) -> String {
        format.compactMap { parts[$0] }.filter { !$0.isEmpty }.joined(separator: " ")
    }

    /// The parts the example has, in the frontend's order, for the list under its id.
    public var listedParts: [EntityIdPart] {
        EntityIdPart.known.filter { parts[$0]?.isEmpty == false }
    }
}
