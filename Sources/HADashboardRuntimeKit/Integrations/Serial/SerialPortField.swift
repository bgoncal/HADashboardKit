import Foundation

/// What the port's information lists (`FIELDS` of `dialog-serial-port-info`), in its order.
public enum SerialPortField: String, CaseIterable, Sendable {
    case device
    case resolvedDevice = "resolved_device"
    case description
    case manufacturer
    case interfaceDescription = "interface_description"
    case interfaceNumber = "interface_number"
    case serialNumber = "serial_number"
    case vendorId = "vid"
    case productId = "pid"
    case deviceRevision = "bcd_device"

    /// What a port says of it; `nil` for what it leaves out, which is not listed.
    public func value(of port: SerialPort) -> String? {
        let text = switch self {
        case .device: port.device
        case .resolvedDevice: port.distinctResolvedDevice
        case .description: port.description
        case .manufacturer: port.manufacturer
        case .interfaceDescription: port.interfaceDescription
        case .interfaceNumber: port.interfaceNumber
        case .serialNumber: port.serialNumber
        case .vendorId: port.vendorId
        case .productId: port.productId
        case .deviceRevision: port.deviceRevisionText
        }
        return text?.isEmpty == false ? text : nil
    }
}
