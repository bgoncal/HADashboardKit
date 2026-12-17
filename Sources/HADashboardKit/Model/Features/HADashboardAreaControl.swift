import Foundation

/// One of the buttons of an `area-controls` feature: every entity of a kind in the area, or one
/// entity. The frontend's `AreaControl`.
public enum HADashboardAreaControl: Equatable, Sendable {
    /// A kind of entity by the frontend's name for it: `light`, `fan`, `switch`, `cover-shutter`,
    /// `cover-garage`…
    case domain(String)
    case entity(String)

    init?(value: HADashboardValue) {
        if let domain = value.stringValue {
            self = .domain(domain)
        } else if let entityId = value["entity_id"]?.stringValue {
            self = .entity(entityId)
        } else {
            return nil
        }
    }
}
