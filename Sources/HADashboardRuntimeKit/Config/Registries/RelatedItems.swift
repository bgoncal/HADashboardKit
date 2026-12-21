import Foundation

/// What an item has to do with, by kind, as `search/related` answers: the ids of each kind.
public struct RelatedItems: Equatable, Sendable {
    public let ids: [RelatedItemType: [String]]

    public init(ids: [RelatedItemType: [String]] = [:]) {
        self.ids = ids
    }

    /// Reads the answer, leaving out kinds this does not know.
    public init(value: HADashboardValue) {
        var ids: [RelatedItemType: [String]] = [:]
        for (key, list) in value.objectValue ?? [:] {
            if let type = RelatedItemType(rawValue: key), let items = list.stringArrayValue {
                ids[type] = items
            }
        }
        self.ids = ids
    }

    public subscript(type: RelatedItemType) -> [String] {
        ids[type] ?? []
    }
}
