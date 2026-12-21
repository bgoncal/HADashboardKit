import Foundation

/// A radio or stick plugged into the server, as an integration names it.
public struct HardwareDongle: Identifiable, Equatable, Sendable {
    public var name: String
    public var manufacturer: String?
    public var description: String?

    public var id: String {
        [name, manufacturer, description].compactMap { $0 }.joined(separator: "|")
    }

    public init(name: String, manufacturer: String? = nil, description: String? = nil) {
        self.name = name
        self.manufacturer = manufacturer
        self.description = description
    }
}
