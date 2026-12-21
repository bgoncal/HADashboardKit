import Foundation

/// A helper as the helpers page lists it (`ha-config-helpers`' rows): its entity, name and type.
public struct HelpersTableRow: Identifiable, Equatable, Sendable {
    public var id: String {
        entityId
    }

    public let entityId: String
    public let name: String
    /// One of the helper domains, or the domain of the integration a helper's entry belongs to.
    public let type: String
    /// Made in the interface, so it can be changed there; one of YAML cannot.
    public let isEditable: Bool
    public let categoryId: String?

    public init(entityId: String, name: String, type: String, isEditable: Bool = true, categoryId: String? = nil) {
        self.entityId = entityId
        self.name = name
        self.type = type
        self.isEditable = isEditable
        self.categoryId = categoryId
    }

    public func matches(_ query: String) -> Bool {
        let query = query.trimmingCharacters(in: .whitespaces)
        return query.isEmpty || [name, entityId, type].contains { $0.localizedStandardContains(query) }
    }
}
