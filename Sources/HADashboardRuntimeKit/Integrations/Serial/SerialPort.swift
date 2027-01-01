import Foundation

/// A serial port (`SerialPort` of `src/data/usb.ts`): where it is, what the device on it says of
/// itself, and who uses it.
public struct SerialPort: Equatable, Sendable, Identifiable {
    public var device: String
    /// The path `device` leads to, for one that is a link.
    public var resolvedDevice: String?
    public var serialNumber: String?
    public var manufacturer: String?
    public var description: String?
    public var interfaceDescription: String?
    public var interfaceNumber: String?
    /// The USB vendor's and product's ids, in hexadecimal.
    public var vendorId: String?
    public var productId: String?
    /// The device's revision, as binary coded decimal.
    public var deviceRevision: Int?
    /// The integrations that know what is on the port.
    public var matchingIntegrations: [String]
    /// Whether the port is connected now.
    public var isPresent: Bool
    public var consumers: [SerialPortConsumer]
    public var discoveryFlows: [SerialPortDiscoveryFlow]
    /// The port as the server sent it, to be copied.
    public var value: HADashboardValue

    public init?(value: HADashboardValue) {
        guard let device = value["device"]?.stringValue else {
            return nil
        }
        self.device = device
        self.resolvedDevice = value["resolved_device"]?.stringValue
        self.serialNumber = value["serial_number"]?.stringValue
        self.manufacturer = value["manufacturer"]?.stringValue
        self.description = value["description"]?.stringValue
        self.interfaceDescription = value["interface_description"]?.stringValue
        self.interfaceNumber = Self.text(value["interface_num"])
        self.vendorId = value["vid"]?.stringValue
        self.productId = value["pid"]?.stringValue
        self.deviceRevision = value["bcd_device"]?.intValue
        self.matchingIntegrations = value["matching_integrations"]?.stringArrayValue ?? []
        self.isPresent = value["present"]?.boolValue ?? true
        self.consumers = (value["consumers"]?.arrayValue ?? []).map(SerialPortConsumer.init(value:))
        self.discoveryFlows = (value["discovery_flows"]?.arrayValue ?? [])
            .compactMap(SerialPortDiscoveryFlow.init(value:))
        self.value = value
    }

    /// The ports of a `usb/list_serial_ports` answer.
    public static func list(from value: HADashboardValue) -> [SerialPort] {
        (value.arrayValue ?? []).compactMap(SerialPort.init(value:))
    }

    public var id: String {
        device
    }

    public var type: SerialPortType {
        if device.hasPrefix("esphome-hass://") {
            return .serialProxy
        }
        if device.contains("://") {
            return .integration
        }
        if Self.filled(vendorId) != nil || Self.filled(productId) != nil {
            return .usb
        }
        return Self.filled(description) != nil || Self.filled(manufacturer) != nil ? .embedded : .unnamed
    }

    /// What the port is called: its interface's description when that says more than the device's,
    /// or else the device's with its manufacturer, or else its path.
    public var name: String {
        if let interface = Self.filled(interfaceDescription), interface != description {
            return interface
        }
        let parts = [Self.filled(description), Self.filled(manufacturer)].compactMap { $0 }
        return parts.isEmpty ? device : parts.joined(separator: " — ")
    }

    /// The integrations that could use the port: none once something uses it, and without those
    /// that already discovered it.
    public var usableIntegrations: [String] {
        guard consumers.isEmpty else {
            return []
        }
        let discovering = Set(discoveryFlows.map(\.domain))
        return matchingIntegrations.filter { !discovering.contains($0) }
    }

    /// Whether one of Modbus's serial connections runs over the port.
    ///
    /// - Parameter devices: the paths those connections are open on.
    public func isUsedByModbus(devices: Set<String>) -> Bool {
        devices.contains(device) || resolvedDevice.map(devices.contains) == true
    }

    /// The device's revision as four hexadecimal digits.
    public var deviceRevisionText: String? {
        deviceRevision.map { String(format: "%04X", $0) }
    }

    /// The path the port leads to, when it says something its address does not.
    public var distinctResolvedDevice: String? {
        resolvedDevice == device ? nil : Self.filled(resolvedDevice)
    }

    private static func filled(_ text: String?) -> String? {
        text?.isEmpty == false ? text : nil
    }

    private static func text(_ value: HADashboardValue?) -> String? {
        value?.stringValue ?? value?.intValue.map(String.init)
    }
}
