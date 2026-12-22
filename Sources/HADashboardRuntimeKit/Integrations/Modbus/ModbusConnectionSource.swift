import Foundation

/// Whether a Modbus connection belongs to config entries or to a hub written in YAML
/// (`ModbusConnectionSource`).
public enum ModbusConnectionSource: String, CaseIterable, Sendable {
    case configEntry = "config_entry"
    case yaml
    /// A source this version does not know.
    case unknown

    public init(name: String?) {
        self = name.flatMap(Self.init(rawValue:)) ?? .unknown
    }
}
