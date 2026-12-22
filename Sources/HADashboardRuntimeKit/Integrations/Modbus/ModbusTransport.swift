import Foundation

/// How a Modbus connection reaches its device (`TRANSPORTS`).
public enum ModbusTransport: String, CaseIterable, Sendable {
    case tcp
    case udp
    case serial
    /// A transport this version does not know, which is shown by the server's own word.
    case unknown

    public init(name: String?) {
        self = name.flatMap(Self.init(rawValue:)) ?? .unknown
    }
}
