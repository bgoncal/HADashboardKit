import Foundation

/// The order of the floors and of the areas on each (`dialog-areas-floors-order`): what it starts
/// with from the registries (`getAreasFloorHierarchy`), what the user moves, and what is sent to
/// the server once saved.
public struct RegistriesAreasOrder: Equatable, Sendable {
    /// The floors in their order, each with its areas.
    public private(set) var floors: [RegistriesAreasOrderFloor]
    /// The areas on no floor.
    public private(set) var areas: [String]

    private let initialFloors: [RegistriesAreasOrderFloor]
    private let initialAreas: [String]
    /// The floor each area was on when the order was read.
    private let originalFloors: [String: String]

    /// - Parameters:
    ///   - floors: The floors, in the registry's order.
    ///   - areas: The areas, in the registry's order.
    public init(floors: [DashboardFloor], areas: [DashboardArea]) {
        let known = Set(floors.map(\.floorId))
        var floorAreas: [String: [String]] = [:]
        var unassigned: [String] = []
        var original: [String: String] = [:]
        for area in areas {
            // The frontend's hierarchy drops the areas of a floor the registry does not have;
            // they are listed here with the areas on no floor, so that none is left out of the
            // order, and are only sent a floor once they are put on one.
            if let floorId = area.floorId, known.contains(floorId) {
                floorAreas[floorId, default: []].append(area.areaId)
                original[area.areaId] = floorId
            } else {
                unassigned.append(area.areaId)
            }
        }
        self.floors = floors.map { RegistriesAreasOrderFloor(id: $0.floorId, areas: floorAreas[$0.floorId] ?? []) }
        self.areas = unassigned
        initialFloors = self.floors
        initialAreas = self.areas
        originalFloors = original
    }

    /// Whether anything was moved: "Save" waits for it.
    public var isDirty: Bool {
        floors != initialFloors || areas != initialAreas
    }

    /// `getAreasOrder`: the areas floor by floor, then the ones on no floor.
    public var areaOrder: [String] {
        floors.flatMap(\.areas) + areas
    }

    /// `getFloorOrder`.
    public var floorOrder: [String] {
        floors.map(\.id)
    }

    /// `_computeFloorChanges`: the areas that are on another floor than they were, with the floor
    /// they are on now, `nil` for none.
    public var floorChanges: [(areaId: String, floorId: String?)] {
        var changes: [(areaId: String, floorId: String?)] = []
        for floor in floors {
            for areaId in floor.areas where originalFloors[areaId] != floor.id {
                changes.append((areaId, floor.id))
            }
        }
        for areaId in areas where originalFloors[areaId] != nil {
            changes.append((areaId, nil))
        }
        return changes
    }

    /// What `_save` sends, in its order: each area that changed floors, then the order of the
    /// areas, then the order of the floors.
    public var requests: [RegistriesServerRequest] {
        floorChanges.map { change in
            .updateArea(
                areaId: change.areaId,
                changes: ["floor_id": change.floorId.map(HADashboardValue.string) ?? .null]
            )
        } + [.reorderAreas(areaIds: areaOrder), .reorderFloors(floorIds: floorOrder)]
    }

    /// The floor an area is on now, `nil` for none.
    public func floor(of areaId: String) -> String? {
        floors.first { $0.areas.contains(areaId) }?.id
    }

    public mutating func moveFloors(fromOffsets source: IndexSet, toOffset destination: Int) {
        floors = HomeEditor.moved(floors, fromOffsets: source, toOffset: destination)
    }

    /// Moves areas within a floor, or within the areas on no floor for `nil`.
    public mutating func moveAreas(inFloor floorId: String?, fromOffsets source: IndexSet, toOffset destination: Int) {
        guard let floorId else {
            areas = HomeEditor.moved(areas, fromOffsets: source, toOffset: destination)
            return
        }
        guard let index = floors.firstIndex(where: { $0.id == floorId }) else {
            return
        }
        floors[index].areas = HomeEditor.moved(floors[index].areas, fromOffsets: source, toOffset: destination)
    }

    /// Puts an area at the end of another floor, or of the areas on no floor for `nil`.
    public mutating func moveArea(_ areaId: String, toFloor floorId: String?) {
        guard floor(of: areaId) != floorId, areaOrder.contains(areaId) else {
            return
        }
        if let floorId, !floors.contains(where: { $0.id == floorId }) {
            return
        }
        for index in floors.indices {
            floors[index].areas.removeAll { $0 == areaId }
        }
        areas.removeAll { $0 == areaId }
        if let floorId, let index = floors.firstIndex(where: { $0.id == floorId }) {
            floors[index].areas.append(areaId)
        } else {
            areas.append(areaId)
        }
    }
}
