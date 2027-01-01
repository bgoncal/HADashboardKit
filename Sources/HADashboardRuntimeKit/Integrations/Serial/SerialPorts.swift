import Foundation

/// The serial ports by what the panel lists them under, each part sorted by name.
public struct SerialPorts: Equatable, Sendable {
    /// Connected, and used by something.
    public var connected: [SerialPort]
    /// Connected, and used by nothing.
    public var available: [SerialPort]
    /// Used by something, and not connected.
    public var disconnected: [SerialPort]

    public init(_ ports: [SerialPort]) {
        let sorted = ports.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
        self.connected = sorted.filter { $0.isPresent && !$0.consumers.isEmpty }
        self.available = sorted.filter { $0.isPresent && $0.consumers.isEmpty }
        self.disconnected = sorted.filter { !$0.isPresent }
    }

    public var isEmpty: Bool {
        connected.isEmpty && available.isEmpty && disconnected.isEmpty
    }

    /// How many ports are connected, used or not.
    public var presentCount: Int {
        connected.count + available.count
    }
}
