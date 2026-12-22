import Foundation

/// A part an entity id is made of (`EntityIdPart`, the frontend's `ENTITY_NAME_TYPES`), in the
/// order the frontend lists them.
public enum EntityIdPart: String, CaseIterable, Sendable {
    case floor
    case area
    case parentDevice = "parent_device"
    case device
    case entity
    /// A part this version does not know.
    case unknown

    /// The parts a format can be made of: all but the unknown one.
    public static let known: [EntityIdPart] = allCases.filter { $0 != .unknown }

    /// `DEFAULT_ENTITY_ID_FORMAT`: what the server uses when no format is set.
    public static let defaultFormat: [EntityIdPart] = [.area, .parentDevice, .device, .entity]

    /// The format in the server's settings (`entity_id_parts` of
    /// `config/entity_registry/settings/get`); the default when it has none.
    public static func format(in settings: HADashboardValue) -> [EntityIdPart] {
        guard let parts = settings["entity_id_parts"]?.arrayValue else {
            return defaultFormat
        }
        return parts.compactMap(\.stringValue).map { EntityIdPart(rawValue: $0) ?? .unknown }
    }
}
