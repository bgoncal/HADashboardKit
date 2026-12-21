import Foundation

/// What an area holds, as its card on the areas page counts it (`AreaStats`).
public struct AreaStats: Equatable, Sendable {
    public let devices: Int
    public let services: Int
    public let entities: Int

    public init(devices: Int = 0, services: Int = 0, entities: Int = 0) {
        self.devices = devices
        self.services = services
        self.entities = entities
    }
}
