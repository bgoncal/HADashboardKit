import Foundation

/// How a serial port reaches Home Assistant, as far as its address and what it says of itself
/// tell.
public enum SerialPortType: String, CaseIterable, Sendable {
    /// A port of an ESPHome device, reached over the network.
    case serialProxy = "serial_proxy"
    /// A port another integration offers, reached by an address of its own.
    case integration
    case usb
    /// A port of the machine itself that says what it is.
    case embedded
    case unnamed
}
