import Foundation

/// A floor of the areas page and the areas on it, in the order the user arranged them.
public struct AreasOverviewFloor: Identifiable, Equatable, Sendable {
    public var id: String {
        floor.floorId
    }

    public let floor: DashboardFloor
    public let areas: [DashboardArea]

    public init(floor: DashboardFloor, areas: [DashboardArea]) {
        self.floor = floor
        self.areas = areas
    }
}
