import Foundation
import HADashboardKit
import HAKit

/// Puts the entities of the house where the card picker lists them.
@MainActor
struct DashboardEntityTreeBuilder {
    typealias Node = DashboardEntityTree.Node

    static let floorPrefix = "floor|"
    private static let areaIcon = "mdi:texture-box"

    private let context: DashboardContext
    private let hass: HomeAssistantSnapshot
    private(set) var entries: [DashboardEntityTree.Entry] = []
    private var names: [String: String] = [:]
    /// The entities of an area that are not under a device of it.
    private var inArea: [String: [String]] = [:]
    /// The devices of an area, or of none, with their entities there.
    private var devices: [Place: [String: [String]]] = [:]
    private var helpers: [String: [String]] = [:]
    private var others: [String: [String]] = [:]

    private enum Place: Hashable {
        case area(String)
        case devices
        case services
    }

    init(context: DashboardContext) {
        self.context = context
        hass = context.hass
    }

    // MARK: Collecting

    mutating func addEntities() {
        for id in hass.entityIds where hass.entities[id]?.isHidden != true {
            guard let entity = context.states.entity(id) else {
                continue
            }
            add(entity, home: hass.context(of: id))
        }
    }

    private mutating func add(_ entity: HAEntity, home: DashboardEntityContext) {
        let id = entity.entityId
        let presenter = context.presenter
        let own = presenter.name(of: .entity, entityId: id, entity: entity)
        let device = home.device?.displayName
        let name = own ?? device ?? id
        names[id] = name
        entries.append(DashboardEntityTree.Entry(
            id: id,
            name: name,
            place: [
                home.area?.name,
                home.device?.parentDeviceId.flatMap { hass.devices[$0]?.displayName },
                own == nil ? nil : device,
            ].compactMap { $0 },
            domain: Domain(rawValue: entity.domain).map(presenter.domainName) ?? entity.domain,
            friendlyName: DashboardEntityAttributes(entity).string("friendly_name") ?? ""
        ))
        if let area = home.area {
            if let device = home.device, home.entry?.areaId == nil {
                add(id, of: device, in: .area(area.areaId))
            } else {
                inArea[area.areaId, default: []].append(id)
            }
        } else if let device = home.device {
            add(id, of: device, in: device.isService ? .services : .devices)
        } else if HelperDomain(rawValue: entity.domain) != nil {
            helpers[entity.domain, default: []].append(id)
        } else {
            others[entity.domain, default: []].append(id)
        }
    }

    private mutating func add(_ entityId: String, of device: DashboardDevice, in place: Place) {
        devices[place, default: [:]][device.id, default: []].append(entityId)
        // A device that belongs to another is listed under it where both are in the same place, for
        // which the other needs a row even without entities of its own.
        guard let parent = device.parentDeviceId.flatMap({ hass.devices[$0] }), self.place(of: parent) == place,
              devices[place]?[parent.id] == nil
        else {
            return
        }
        devices[place]?[parent.id] = []
    }

    private func place(of device: DashboardDevice) -> Place {
        if let area = hass.areaId(of: device), hass.area(area) != nil {
            return .area(area)
        }
        return device.isService ? .services : .devices
    }

    // MARK: Building

    func home() -> [Node] {
        let hierarchy = AreasFloorHierarchy(floors: hass.floors, areas: hass.areas)
        let floors: [Node] = hierarchy.floors.compactMap { item in
            let id = Self.floorPrefix + item.id
            let areas = item.areas.compactMap { area($0, in: id) }
            guard let floor = hass.floor(item.id), !areas.isEmpty else {
                return nil
            }
            return Node(id: id, name: floor.name, icon: floor.displayIcon, children: areas)
        }
        let other = hierarchy.areas.compactMap { area($0, in: "other_areas") }
        if floors.isEmpty || other.isEmpty {
            return floors + other
        }
        let name = words.text("cardpicker.other_areas")
        return floors + [Node(id: "other_areas", name: name, icon: Self.areaIcon, children: other)]
    }

    func unassigned() -> [Node] {
        [
            section("entities", icon: "mdi:shape", domainNodes(others, in: "entities")),
            section("helpers", icon: "mdi:toggle-switch", domainNodes(helpers, in: "helpers")),
            section("devices", icon: "mdi:puzzle", deviceNodes(.devices, in: "devices")),
            section("services", icon: "mdi:home-assistant", deviceNodes(.services, in: "services")),
        ].compactMap { $0 }
    }

    private var words: DashboardFrontendWords {
        context.strings.form.words
    }

    private func section(_ id: String, icon: String, _ children: [Node]) -> Node? {
        children.isEmpty ? nil : Node(id: id, name: words.text("cardpicker.\(id)"), icon: icon, children: children)
    }

    private func area(_ areaId: String, in parent: String) -> Node? {
        let id = "\(parent)/area|\(areaId)"
        let children = deviceNodes(.area(areaId), in: id) + entityNodes(inArea[areaId] ?? [], in: id)
        guard let area = hass.area(areaId), !children.isEmpty else {
            return nil
        }
        return Node(id: id, name: area.name, icon: area.icon ?? Self.areaIcon, children: children)
    }

    private func deviceNodes(_ place: Place, in parent: String) -> [Node] {
        let there = devices[place] ?? [:]
        let roots = there.keys.filter { id in
            hass.devices[id]?.parentDeviceId.map { there[$0] == nil } ?? true
        }
        return deviceNodes(roots, among: there, in: parent)
    }

    private func deviceNodes(_ ids: [String], among there: [String: [String]], in parent: String) -> [Node] {
        ids.map { deviceId in
            let id = "\(parent)/device|\(deviceId)"
            let nested = there.keys.filter { hass.devices[$0]?.parentDeviceId == deviceId && $0 != deviceId }
            return Node(
                id: id,
                name: hass.devices[deviceId]?.displayName ?? deviceId,
                icon: "mdi:devices",
                children: deviceNodes(nested, among: there, in: id) + entityNodes(there[deviceId] ?? [], in: id)
            )
        }
        .sorted(by: Self.isBefore)
    }

    private func domainNodes(_ groups: [String: [String]], in parent: String) -> [Node] {
        groups.map { domain, ids in
            let id = "\(parent)/domain|\(domain)"
            return Node(
                id: id,
                name: Domain(rawValue: domain).map(context.presenter.domainName) ?? domain,
                children: entityNodes(ids, in: id)
            )
        }
        .sorted(by: Self.isBefore)
    }

    private func entityNodes(_ ids: [String], in parent: String) -> [Node] {
        ids.map { Node(id: "\(parent)/\($0)", name: names[$0] ?? $0, entityId: $0) }.sorted(by: Self.isBefore)
    }

    /// By name, and by address where the names are the same, for the order to be the same every time.
    private static func isBefore(_ first: Node, _ second: Node) -> Bool {
        switch first.name.localizedStandardCompare(second.name) {
        case .orderedAscending: true
        case .orderedDescending: false
        case .orderedSame: first.id < second.id
        }
    }
}
