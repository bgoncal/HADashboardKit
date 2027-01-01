import Foundation

/// What uses a serial port: an integration's entry, or an app (`SerialPortConsumer.kind`).
public enum SerialPortConsumerKind: String, CaseIterable, Sendable {
    case configEntry = "config_entry"
    case app
    /// A kind this version does not know, which is only named.
    case unknown

    public init(name: String?) {
        self = name.flatMap(Self.init(rawValue:)) ?? .unknown
    }
}
