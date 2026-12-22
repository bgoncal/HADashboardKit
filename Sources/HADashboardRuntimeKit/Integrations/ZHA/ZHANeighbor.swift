import Foundation

/// A neighbour a device reports (`Neighbor`): who it is, how good the link is, and what it is to
/// the device (`Child`, `Parent`, `Sibling`…). The server sends every field as text.
public struct ZHANeighbor: Equatable, Sendable, Identifiable {
    public var ieee: String
    public var nwk: String
    public var lqi: String
    public var depth: String
    public var relationship: String

    public init(ieee: String, nwk: String = "", lqi: String = "", depth: String = "", relationship: String = "") {
        self.ieee = ieee
        self.nwk = nwk
        self.lqi = lqi
        self.depth = depth
        self.relationship = relationship
    }

    public init?(value: HADashboardValue) {
        guard let ieee = value["ieee"]?.stringValue else {
            return nil
        }
        self.init(
            ieee: ieee,
            nwk: value["nwk"]?.stringValue ?? "",
            lqi: value["lqi"]?.stringValue ?? "",
            depth: value["depth"]?.stringValue ?? "",
            relationship: value["relationship"]?.stringValue ?? ""
        )
    }

    public var id: String { ieee }

    /// The link quality as a number; `nil` when the neighbour reports none.
    public var linkQuality: Double? {
        lqi.isEmpty ? nil : Double(lqi)
    }

    /// Whether the neighbour is a child of the device that reports it.
    public var isChild: Bool {
        relationship == "Child"
    }
}
