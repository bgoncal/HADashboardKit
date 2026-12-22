import Foundation

/// What a device offers automations (`device_automation/<kind>/list`).
public enum RegistriesDeviceAutomationKind: String, CaseIterable, Sendable {
    case trigger
    case condition
    case action
}
