import Foundation

/// The cards a device's page sorts its entities into, in the order it shows them
/// (`DEVICE_ENTITY_CATEGORIES`).
public enum DeviceEntityCategory: String, CaseIterable, Sendable {
    case control
    case sensor
    case notify
    case event
    case assist
    case config
    case diagnostic

    /// `SENSOR_ENTITIES`: the domains that say something rather than do it.
    static let sensorDomains: Set<String> = Set(
        [Domain.sensor, .binarySensor, .calendar, .camera, .deviceTracker, .image, .weather].map(\.rawValue)
    )

    /// `ASSIST_ENTITIES`: the domains of a voice assistant's parts.
    static let assistDomains: Set<String> = Set([Domain.assistSatellite, .conversation, .stt, .tts].map(\.rawValue))

    /// `computeDeviceEntityCategory`.
    public init(entity: ConfigEntity) {
        let domain = entity.domain
        if Self.assistDomains.contains(domain) {
            self = .assist
        } else if domain == Domain.event.rawValue {
            self = .event
        } else if domain == Domain.notify.rawValue {
            self = .notify
        } else if let category = entity.entityCategory {
            self = category == .diagnostic ? .diagnostic : .config
        } else if Self.sensorDomains.contains(domain) {
            self = .sensor
        } else {
            self = .control
        }
    }
}
