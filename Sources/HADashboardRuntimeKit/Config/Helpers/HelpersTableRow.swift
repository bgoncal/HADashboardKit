import Foundation

/// A helper as the helpers page lists it (`ha-config-helpers`' rows): its entity, name and type.
public struct HelpersTableRow: Identifiable, Equatable, Sendable {
    /// Its entity's id, or its entry's when it has no entity.
    public let id: String
    /// `nil` for the entry of a helper integration that has no entity.
    public let entityId: String?
    public let name: String
    /// One of the helper domains, or the domain of the integration that makes the helper.
    public let type: String
    /// Made in the interface, so it can be changed there; one of YAML cannot.
    public let isEditable: Bool
    public let categoryId: String?
    public let status: HelpersTableRowStatus

    public init(
        entityId: String,
        name: String,
        type: String,
        isEditable: Bool = true,
        categoryId: String? = nil,
        isDisabled: Bool = false
    ) {
        self.id = entityId
        self.entityId = entityId
        self.name = name
        self.type = type
        self.isEditable = isEditable
        self.categoryId = categoryId
        self.status = isDisabled ? .disabled : .active
    }

    /// The row of an entry that has no entity, which is changed through its options.
    public init(entry: ConfigEntry) {
        self.id = entry.entryId
        self.entityId = nil
        self.name = entry.title
        self.type = entry.domain
        self.isEditable = true
        self.categoryId = nil
        self.status = .withoutEntity(entry.state)
    }

    public func matches(_ query: String) -> Bool {
        let query = query.trimmingCharacters(in: .whitespaces)
        return query.isEmpty || [name, entityId, type].compactMap { $0 }.contains {
            $0.localizedStandardContains(query)
        }
    }
}
