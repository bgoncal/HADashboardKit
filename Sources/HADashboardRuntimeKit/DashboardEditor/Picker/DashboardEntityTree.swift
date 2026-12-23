import Foundation
import HADashboardKit
import HAKit

/// The entities of the house by floor, area and device, as the card picker lists them
/// (`entity-tree-builder.ts`).
@MainActor
public struct DashboardEntityTree {
    /// A row of the tree: something that holds others, or an entity.
    public struct Node: Identifiable, Equatable, Sendable {
        /// Where in the tree it is, which is different for the same thing in two places.
        public let id: String
        public let name: String
        public let icon: String?
        public let entityId: String?
        public let children: [Node]

        init(id: String, name: String, icon: String? = nil, entityId: String? = nil, children: [Node] = []) {
            self.id = id
            self.name = name
            self.icon = icon
            self.entityId = entityId
            self.children = children
        }
    }

    /// An entity as the search finds it.
    public struct Entry: Identifiable, Equatable, Sendable {
        public let id: String
        public let name: String
        /// Where it is: its area, the device its device belongs to, and its device.
        public let place: [String]
        public let domain: String
        let friendlyName: String
    }

    /// The floors with their areas, or the areas of a house without floors.
    public let home: [Node]
    /// What is in no area.
    public let unassigned: [Node]
    public let entries: [Entry]

    private static let searchLimit = 100

    public init(context: DashboardContext) {
        var builder = DashboardEntityTreeBuilder(context: context)
        builder.addEntities()
        home = builder.home()
        unassigned = builder.unassigned()
        entries = builder.entries
    }

    /// What is open at first: the only floor there is.
    public var initiallyExpanded: Set<String> {
        let floors = home.filter { $0.id.hasPrefix(DashboardEntityTreeBuilder.floorPrefix) }
        return floors.count == 1 ? Set(floors.map(\.id)) : []
    }

    /// The entities every word of the search is said of, those it names first.
    public func matching(_ search: String) -> [Entry] {
        let terms = search.split(whereSeparator: \.isWhitespace)
        guard !terms.isEmpty else {
            return []
        }
        let found = entries.filter { entry in
            let text = ([entry.name, entry.friendlyName, entry.domain, entry.id] + entry.place).joined(separator: " ")
            return terms.allSatisfy { text.localizedStandardContains($0) }
        }
        let isNamed = { (entry: Entry) in terms.allSatisfy { entry.name.localizedStandardContains($0) } }
        let sorted = found.filter(isNamed) + found.filter { !isNamed($0) }
        return Array(sorted.prefix(Self.searchLimit))
    }
}
