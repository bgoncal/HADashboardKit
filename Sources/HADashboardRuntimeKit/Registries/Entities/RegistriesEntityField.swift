import Foundation

/// The fields of the entity settings (`entity-registry-settings-editor`), by the name each has in
/// the form's values.
public enum RegistriesEntityField: String, CaseIterable, Sendable {
    /// Whether the entity stands for its device's main function, and so has no name of its own.
    case mainEntity = "main_entity"
    case name
    case icon
    /// What a switch is shown as: a switch or an outlet.
    case switchAs = "switch_as"
    /// What a cover or a binary sensor is shown as, `default` for what its integration says.
    case deviceClass = "device_class"
    case unitOfMeasurement = "unit_of_measurement"
    case defaultCode = "default_code"
    case calendarColor = "calendar_color"
    case associatedZone = "associated_zone"
    /// The decimals a sensor is shown with, `default` for what its integration suggests.
    case precision
    /// The part of the entity id after its domain.
    case entityId = "entity_id"
    case areaId = "area_id"
    case labels
    case enabled
    case visible
    /// The visible switch of a disabled entity: off, and not the user's to change.
    case visibleLocked = "visible_locked"
    case useDeviceArea = "use_device_area"
    /// The device-area switch of a main entity: on, and not the user's to change.
    case useDeviceAreaForced = "use_device_area_forced"
    case unknown
}
