import Foundation

/// What the areas page presents: the editor of a new area or floor, or of a floor that exists.
enum RegistriesAreasTarget: Identifiable {
    case newArea
    case newFloor
    case floor(floorId: String)

    var id: String {
        switch self {
        case .newArea: "new-area"
        case .newFloor: "new-floor"
        case let .floor(floorId): "floor-\(floorId)"
        }
    }
}
