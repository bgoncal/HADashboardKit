import Foundation

/// Where the user has to be for a `location` condition to hold: the frontend's
/// `LocationCondition`.
public struct HADashboardLocationCondition: Equatable, Sendable {
    /// The old way of naming the zones: by what the person's state says while in them.
    public let locations: [String]
    /// The zones, named directly or through a label, an area or a floor.
    public let target: HADashboardTarget?
    /// `nil` is the frontend's default, any of the zones the person is in.
    public let matchMode: HADashboardLocationMatchMode?
    /// Holds while the person is away from home.
    public let isAway: Bool?

    init(value: HADashboardValue) {
        self.locations = value["locations"]?.stringArrayValue ?? []
        self.target = HADashboardTarget(value: value["target"])
        self.matchMode = value.word("match_mode", unknown: .unknown)
        self.isAway = value["away"]?.boolValue
    }
}
