import Foundation

/// A message of the `zha/devices/permit` subscription: a line of the integration's log, or a
/// device that joined and how far its setup is.
public enum ZHAPermitEvent: Equatable, Sendable {
    /// `log_output`: a line of the log.
    case log(String)
    /// `device_joined`, `raw_device_initialized`, `device_fully_initialized`: the device as it is
    /// now.
    case device(ZHADevice)
    /// A message this version does not know.
    case unknown

    /// The types of the messages that carry a device (`DEVICE_MESSAGE_TYPES`).
    public static let deviceMessageTypes = ["device_joined", "raw_device_initialized", "device_fully_initialized"]

    public init(value: HADashboardValue) {
        let type = value["type"]?.stringValue
        if type == "log_output", let message = value["log_entry"]?["message"]?.stringValue {
            self = .log(message)
        } else if let type, Self.deviceMessageTypes.contains(type),
                  let device = value["device_info"].flatMap(ZHADevice.init(value:)) {
            self = .device(device)
        } else {
            self = .unknown
        }
    }
}
