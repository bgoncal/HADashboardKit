import Foundation

/// What an action or a card is aimed at: entities, devices, areas, floors and labels. The
/// frontend's `HassServiceTarget`, where each may be one id or a list of them.
public struct HADashboardTarget: Equatable, Sendable {
    public let entityIds: [String]
    public let deviceIds: [String]
    public let areaIds: [String]
    public let floorIds: [String]
    public let labelIds: [String]
    /// The whole mapping, for what a target carries beyond the five lists (what a condition's
    /// target excludes, for one).
    public let raw: HADashboardValue

    public init?(value: HADashboardValue?) {
        guard let value, value.objectValue != nil else {
            return nil
        }
        self.entityIds = value["entity_id"]?.stringArrayValue ?? []
        self.deviceIds = value["device_id"]?.stringArrayValue ?? []
        self.areaIds = value["area_id"]?.stringArrayValue ?? []
        self.floorIds = value["floor_id"]?.stringArrayValue ?? []
        self.labelIds = value["label_id"]?.stringArrayValue ?? []
        self.raw = value
    }

    /// Whether the target names nothing.
    public var isEmpty: Bool {
        entityIds.isEmpty && deviceIds.isEmpty && areaIds.isEmpty && floorIds.isEmpty && labelIds.isEmpty
    }
}
