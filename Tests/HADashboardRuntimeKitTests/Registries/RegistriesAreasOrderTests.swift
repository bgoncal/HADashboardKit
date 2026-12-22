import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// The order of floors and areas against `dialog-areas-floors-order` and
/// `areas-floor-hierarchy.ts`: what it starts with and exactly what it sends.
struct RegistriesAreasOrderTests {
    private let floors = [
        DashboardFloor(floorId: "ground", name: "Ground"),
        DashboardFloor(floorId: "first", name: "First"),
        DashboardFloor(floorId: "attic", name: "Attic"),
    ]
    private let areas = [
        DashboardArea(areaId: "kitchen", name: "Kitchen", floorId: "ground"),
        DashboardArea(areaId: "garden", name: "Garden"),
        DashboardArea(areaId: "bedroom", name: "Bedroom", floorId: "first"),
        DashboardArea(areaId: "living", name: "Living room", floorId: "ground"),
        DashboardArea(areaId: "shed", name: "Shed", floorId: "gone"),
    ]

    private var order: RegistriesAreasOrder {
        RegistriesAreasOrder(floors: floors, areas: areas)
    }

    @Test func theHierarchyIsTheRegistries() {
        let order = order
        #expect(order.floors == [
            RegistriesAreasOrderFloor(id: "ground", areas: ["kitchen", "living"]),
            RegistriesAreasOrderFloor(id: "first", areas: ["bedroom"]),
            RegistriesAreasOrderFloor(id: "attic", areas: []),
        ])
        // An area of a floor that is gone is kept with the ones on no floor.
        #expect(order.areas == ["garden", "shed"])
        #expect(order.areaOrder == ["kitchen", "living", "bedroom", "garden", "shed"])
        #expect(order.floorOrder == ["ground", "first", "attic"])
        #expect(!order.isDirty)
        #expect(order.floorChanges.isEmpty)
        #expect(order.floor(of: "living") == "ground")
        #expect(order.floor(of: "garden") == nil)
    }

    @Test func nothingMovedSendsOnlyTheTwoOrders() {
        #expect(order.requests == [
            .reorderAreas(areaIds: ["kitchen", "living", "bedroom", "garden", "shed"]),
            .reorderFloors(floorIds: ["ground", "first", "attic"]),
        ])
    }

    @Test func floorsAndAreasAreMovedWithinTheirLists() {
        var order = order
        order.moveFloors(fromOffsets: [2], toOffset: 0)
        order.moveAreas(inFloor: "ground", fromOffsets: [1], toOffset: 0)
        order.moveAreas(inFloor: nil, fromOffsets: [0], toOffset: 2)
        order.moveAreas(inFloor: "nowhere", fromOffsets: [0], toOffset: 1)
        #expect(order.isDirty)
        #expect(order.floorOrder == ["attic", "ground", "first"])
        #expect(order.areaOrder == ["living", "kitchen", "bedroom", "shed", "garden"])
        // Nothing changed floors.
        #expect(order.floorChanges.isEmpty)
        #expect(order.requests.map(\.command) == ["config/area_registry/reorder", "config/floor_registry/reorder"])
    }

    @Test func anAreaMovedToAnotherFloorIsUpdatedBeforeTheOrders() {
        var order = order
        order.moveArea("kitchen", toFloor: "attic")
        order.moveArea("living", toFloor: nil)
        order.moveArea("garden", toFloor: "first")
        // Where it already is, a floor that does not exist, an area that does not exist.
        order.moveArea("bedroom", toFloor: "first")
        order.moveArea("bedroom", toFloor: "nowhere")
        order.moveArea("cellar", toFloor: "attic")
        #expect(order.floors == [
            RegistriesAreasOrderFloor(id: "ground", areas: []),
            RegistriesAreasOrderFloor(id: "first", areas: ["bedroom", "garden"]),
            RegistriesAreasOrderFloor(id: "attic", areas: ["kitchen"]),
        ])
        #expect(order.areas == ["shed", "living"])
        #expect(order.requests == [
            .updateArea(areaId: "garden", changes: ["floor_id": "first"]),
            .updateArea(areaId: "kitchen", changes: ["floor_id": "attic"]),
            .updateArea(areaId: "living", changes: ["floor_id": .null]),
            .reorderAreas(areaIds: ["bedroom", "garden", "kitchen", "shed", "living"]),
            .reorderFloors(floorIds: ["ground", "first", "attic"]),
        ])
        // An area with no floor is sent a null, as the frontend sends it.
        #expect(order.requests[2].command == "config/area_registry/update")
        #expect(order.requests[2].data["area_id"] == "living")
        // The null is in what is sent, not left out.
        #expect(order.requests[2].data.objectValue?["floor_id"] == HADashboardValue.null)
    }

    @Test func anAreaPutBackWhereItWasChangesNothing() {
        var order = order
        order.moveArea("garden", toFloor: "ground")
        order.moveArea("garden", toFloor: nil)
        #expect(order.floorChanges.isEmpty)
        #expect(order.areas == ["shed", "garden"])
        #expect(order.isDirty)
    }
}
