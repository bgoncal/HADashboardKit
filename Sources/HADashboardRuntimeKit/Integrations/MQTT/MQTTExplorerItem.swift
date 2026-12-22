import Foundation

/// What the explorer's details are asked of (`MQTTExplorerItem`): an entity, a device, or an
/// artifact (a device trigger or a tag scanner).
public enum MQTTExplorerItem: Equatable, Sendable {
    case entity(String)
    case device(String)
    case artifact(String)

    /// The field the item is sent as.
    public var key: String {
        switch self {
        case .entity: "entity_id"
        case .device: "device_id"
        case .artifact: "artifact_id"
        }
    }

    public var id: String {
        switch self {
        case let .entity(id), let .device(id), let .artifact(id): id
        }
    }
}
