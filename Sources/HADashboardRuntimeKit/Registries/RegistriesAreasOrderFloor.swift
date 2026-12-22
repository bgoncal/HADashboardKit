import Foundation

/// A floor of the order of floors and areas, with the areas on it in their order.
public struct RegistriesAreasOrderFloor: Equatable, Identifiable, Sendable {
    public let id: String
    public var areas: [String]

    public init(id: String, areas: [String]) {
        self.id = id
        self.areas = areas
    }
}
