import Foundation

/// What the entity settings read besides the entity's entry: its state, its device, the units
/// the server can convert what it measures to, and the helper it belongs to.
public struct RegistriesEntityEditorInput: Equatable, Sendable {
    public var entry: RegistriesEntityEntry
    /// The entity's state, `nil` for an entity that has none: one that is disabled or gone.
    public var state: String?
    /// The attributes of the entity's state.
    public var attributes: [String: HADashboardValue]
    /// What the entity's device is called, `nil` when the entity has no device the registry knows.
    public var deviceName: String?
    public var isDeviceDisabled: Bool
    /// What the area of the entity's device is called.
    public var deviceAreaName: String?
    /// The units a sensor or a number of the entity's device class can be shown in
    /// (`sensor/device_class_convertible_units`, `number/device_class_convertible_units`).
    public var convertibleUnits: [String]
    /// The entry of the helper the entity is, when its integration is a helper.
    public var helperEntry: ConfigEntry?

    public init(
        entry: RegistriesEntityEntry,
        state: String? = nil,
        attributes: [String: HADashboardValue] = [:],
        deviceName: String? = nil,
        isDeviceDisabled: Bool = false,
        deviceAreaName: String? = nil,
        convertibleUnits: [String] = [],
        helperEntry: ConfigEntry? = nil
    ) {
        self.entry = entry
        self.state = state
        self.attributes = attributes
        self.deviceName = deviceName
        self.isDeviceDisabled = isDeviceDisabled
        self.deviceAreaName = deviceAreaName
        self.convertibleUnits = convertibleUnits
        self.helperEntry = helperEntry
    }

    /// Whether the registry knows the entity's device (`this._device`).
    public var hasDevice: Bool {
        deviceName != nil
    }

    /// The unit the entity's state has now.
    public var stateUnit: String? {
        attributes["unit_of_measurement"].flatMap { $0.isNull ? nil : $0.stringValue }
    }

    /// What the entity is: what the user said, else what its integration says
    /// (`_effectiveDeviceClass`, before the form changes it).
    public var effectiveDeviceClass: String? {
        [entry.deviceClass, entry.originalDeviceClass].compactMap { $0 }.first { !$0.isEmpty }
    }
}
