import HADashboardKit

/// The entities a dashboard already shows (`computeUsedEntities`), which a new card prefers not to
/// repeat.
enum DashboardUsedEntities {
    private static let lists = ["entities", "cards", "elements", "badges", "sections"]

    static func ids(in dashboard: HADashboardValue) -> Set<String> {
        var ids: Set<String> = []
        for view in dashboard["views"]?.arrayValue ?? [] {
            collect(view, into: &ids)
        }
        return ids
    }

    private static func collect(_ value: HADashboardValue, into ids: inout Set<String>) {
        guard value.objectValue != nil else {
            if let entity = value.stringValue {
                ids.insert(entity)
            }
            return
        }
        for key in ["entity", "camera_image"] {
            if let entity = value[key]?.stringValue {
                ids.insert(entity)
            }
        }
        for key in ["tap_action", "hold_action"] {
            guard let action = value[key], ["call-service", "perform-action"].contains(action["action"]?.stringValue)
            else {
                continue
            }
            for target in ["service_data", "data", "target"] {
                ids.formUnion(action[target]?["entity_id"]?.stringArrayValue ?? [])
            }
        }
        if let card = value["card"], card.objectValue != nil {
            collect(card, into: &ids)
        }
        for key in lists {
            value[key]?.arrayValue?.forEach { collect($0, into: &ids) }
        }
    }
}
