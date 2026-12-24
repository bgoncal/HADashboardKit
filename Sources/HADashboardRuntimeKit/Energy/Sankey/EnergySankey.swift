import Foundation

/// A flow diagram of the energy dashboard: where electricity, gas or water came from and where it went, as
/// columns of nodes from the sources to the devices, and the links between them. What the frontend's six
/// `*-sankey` cards hand their chart, laid out in its order.
public struct EnergySankey: Equatable, Sendable {
    public struct Node: Equatable, Sendable, Identifiable {
        /// What colour a node takes.
        public enum Tint: Hashable, Sendable {
            /// A kind of source's, or the home's.
            case category(EnergySourcesTableCategory)
            /// A device's, by its place on the frontend's chart palette, from 0.
            case palette(Int)
            /// What is not known, or too little to tell apart.
            case other
        }

        public let id: String
        /// `nil` for the devices that use too little to be drawn one by one.
        public let label: EnergyLabel?
        public let value: Double
        public let tint: Tint
        /// The entity it is about, for one that has one.
        public let entityId: String?

        public init(id: String, label: EnergyLabel?, value: Double, tint: Tint, entityId: String? = nil) {
            self.id = id
            self.label = label
            self.value = value
            self.tint = tint
            self.entityId = entityId
        }
    }

    public struct Link: Equatable, Sendable {
        public let source: String
        public let target: String
        public let value: Double

        public init(source: String, target: String, value: Double) {
            self.source = source
            self.target = target
            self.value = value
        }
    }

    /// From the sources to the devices.
    public let columns: [[Node]]
    public let links: [Link]

    public init(columns: [[Node]], links: [Link]) {
        self.columns = columns
        self.links = links
    }

    /// Whether nothing flowed.
    public var isEmpty: Bool {
        columns.isEmpty
    }

    public func node(_ id: String) -> Node? {
        columns.lazy.joined().first { $0.id == id }
    }
}
