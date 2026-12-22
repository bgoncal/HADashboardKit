import Foundation

/// The domains whose entities a new scene does not keep (`SCENE_IGNORED_DOMAINS` of
/// `src/data/scene.ts`).
public enum RegistriesSceneIgnoredDomain: String, CaseIterable, Sendable {
    case binarySensor = "binary_sensor"
    case button
    case configuration
    case deviceTracker = "device_tracker"
    case event
    case imageProcessing = "image_processing"
    case infrared
    case inputButton = "input_button"
    case persistentNotification = "persistent_notification"
    case person
    case radioFrequency = "radio_frequency"
    case scene
    case schedule
    case script
    case sensor
    case sun
    case update
    case weather
    case zone
}
