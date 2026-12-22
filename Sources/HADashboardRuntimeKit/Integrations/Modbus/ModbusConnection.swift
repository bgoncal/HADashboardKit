import Foundation

/// A connection to a Modbus device (`ModbusConnection`): how and where it reaches the device,
/// whether it is up, and who holds it with the units each talks to.
public struct ModbusConnection: Equatable, Sendable, Identifiable {
    /// Who holds a connection: a config entry by its id, or a YAML hub by its name.
    public struct Holder: Equatable, Sendable, Identifiable {
        public var id: String
        public var units: [Int]

        public init(id: String, units: [Int]) {
            self.id = id
            self.units = units
        }
    }

    /// The transport as the server names it.
    public var transportName: String
    /// The host, or the serial device's path.
    public var target: String
    /// The port of a network connection; `nil` for a serial one.
    public var port: Int?
    public var isConnected: Bool
    public var source: ModbusConnectionSource
    /// The holders, by id so the list is always the same.
    public var holders: [Holder]

    public init(
        transportName: String,
        target: String,
        port: Int? = nil,
        isConnected: Bool = true,
        source: ModbusConnectionSource = .configEntry,
        holders: [Holder] = []
    ) {
        self.transportName = transportName
        self.target = target
        self.port = port
        self.isConnected = isConnected
        self.source = source
        self.holders = holders
    }

    public init?(value: HADashboardValue) {
        guard let endpoint = value["endpoint"]?.arrayValue, endpoint.count >= 2,
              let transport = endpoint[0].stringValue, let target = endpoint[1].stringValue else {
            return nil
        }
        self.init(
            transportName: transport,
            target: target,
            port: endpoint.count > 2 ? endpoint[2].intValue : nil,
            isConnected: value["connected"]?.boolValue ?? false,
            source: ModbusConnectionSource(name: value["source"]?.stringValue),
            holders: (value["units"]?.objectValue ?? [:]).sorted { $0.key < $1.key }.map { id, units in
                Holder(id: id, units: (units.arrayValue ?? []).compactMap(\.intValue))
            }
        )
    }

    public var id: String {
        "\(source.rawValue)|\(transportName)|\(endpointTarget)"
    }

    public var transport: ModbusTransport {
        ModbusTransport(name: transportName)
    }

    /// `modbusSerialDevice`: the serial port the connection runs over, when it is not a network
    /// connection.
    public var serialDevice: String? {
        transportName == "serial" ? target : nil
    }

    /// `modbusEndpointTarget`: the device's address, as `host:port` or as a device path.
    public var endpointTarget: String {
        port.map { "\(target):\($0)" } ?? target
    }

    /// `modbusUnitCount`: how many units are talked to over the connection, every holder's
    /// counted.
    public var unitCount: Int {
        holders.reduce(0) { $0 + $1.units.count }
    }

    /// The connections of a `modbus/connections/list` answer, by their address as the frontend
    /// sorts them.
    public static func list(from value: HADashboardValue) -> [ModbusConnection] {
        (value["connections"]?.arrayValue ?? []).compactMap(ModbusConnection.init(value:))
            .sorted { $0.endpointTarget.localizedCaseInsensitiveCompare($1.endpointTarget) == .orderedAscending }
    }
}
