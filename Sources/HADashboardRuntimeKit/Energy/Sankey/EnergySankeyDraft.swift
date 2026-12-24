import HADashboardStrategiesKit

/// A flow diagram while it is put together: nodes with the place the frontend gives them, links that may
/// leave their size to be worked out, and the devices under the home.
struct EnergySankeyDraft {
    typealias Node = EnergySankey.Node

    /// A device to draw, and the one its use is part of.
    struct Device {
        let node: Node
        let parent: String?
    }

    /// The frontend's `index` of what is between the home and the devices.
    private enum Place {
        static let floor = 2
        static let area = 3
        static let device = 4
    }

    static let home = "home"

    private(set) var nodes: [(node: Node, place: Int)] = []
    private(set) var links: [(source: String, target: String, value: Double?)] = []

    mutating func add(_ node: Node, place: Int) {
        nodes.append((node, place))
    }

    /// - Parameter value: `nil` for as much as is left of both ends.
    mutating func link(_ source: String, _ target: String, _ value: Double? = nil) {
        links.append((source, target, value))
    }

    // MARK: - Devices

    /// Adds the devices, each linked to the one it is part of or, through its floor and area, to the root, and
    /// what they leave of what reached the root.
    ///
    /// - Parameters:
    ///   - total: what reached the root.
    ///   - ignoredRest: how much may be left without being drawn.
    mutating func add(
        _ devices: [Device],
        to root: String,
        of total: Double,
        ignoredRest: Double,
        grouping: EnergySankeyGrouping
    ) {
        for device in devices {
            if let parent = device.parent {
                link(parent, device.node.id)
            }
        }
        let topLevel = devices.filter { $0.parent == nil }.map(\.node)
        if grouping.byArea || grouping.byFloor {
            addGroups(topLevel, to: root, grouping: grouping)
        } else {
            for node in topLevel {
                link(root, node.id, node.value)
            }
        }
        let parents = Dictionary(
            devices.compactMap { device in device.parent.map { (device.node.id, $0) } },
            uniquingKeysWith: { first, _ in first }
        )
        let sections = Self.sections(of: devices.map(\.node), parents: parents)
        for (index, section) in sections.enumerated() {
            for node in section {
                add(node, place: Place.device + index)
            }
        }
        let rest = topLevel.reduce(total) { $0 - $1.value }
        if rest > ignoredRest {
            let id = "untracked"
            add(
                Node(id: id, label: .phrase(.untrackedConsumption), value: rest, tint: .other),
                place: Place.device - 1 + sections.count
            )
            link(root, id, rest)
        }
    }

    /// `_groupByFloorAndArea`, and the nodes and links the cards make of it: the highest floor first, and
    /// what is on none of them after.
    private mutating func addGroups(_ devices: [Node], to root: String, grouping: EnergySankeyGrouping) {
        struct AreaGroup {
            let area: DashboardArea?
            var devices: [Node] = []

            var value: Double {
                devices.reduce(0) { $0 + $1.value }
            }
        }
        struct FloorGroup {
            let floor: DashboardFloor?
            var areas: [AreaGroup] = []

            var value: Double {
                areas.reduce(0) { $0 + $1.value }
            }
        }

        var floors = [FloorGroup(floor: nil)]
        for device in devices {
            let place = grouping.place(device.entityId ?? device.id)
            // A device in no area is on no floor.
            let floor = place.area == nil ? nil : place.floor
            let index = floors.firstIndex { $0.floor?.floorId == floor?.floorId } ?? {
                floors.append(FloorGroup(floor: floor))
                return floors.count - 1
            }()
            if let area = floors[index].areas.firstIndex(where: { $0.area?.areaId == place.area?.areaId }) {
                floors[index].areas[area].devices.append(device)
            } else {
                floors[index].areas.append(AreaGroup(area: place.area, devices: [device]))
            }
        }
        let ordered = floors.enumerated().sorted { first, second in
            let levels = (first.element.floor?.level ?? .min, second.element.floor?.level ?? .min)
            return levels.0 != levels.1 ? levels.0 > levels.1 : first.offset < second.offset
        }.map(\.element)
        for group in ordered {
            var above = root
            if grouping.byFloor, let floor = group.floor {
                above = "floor_\(floor.floorId)"
                add(
                    Node(id: above, label: .name(floor.name), value: group.value, tint: .category(.home)),
                    place: Place.floor
                )
                link(root, above)
            }
            // Those in no area last, as the frontend has them.
            for area in group.areas.filter({ $0.area != nil }) + group.areas.filter({ $0.area == nil }) {
                var target = above
                if grouping.byArea, let registered = area.area {
                    target = "area_\(registered.areaId)"
                    add(
                        Node(id: target, label: .name(registered.name), value: area.value, tint: .category(.home)),
                        place: Place.area
                    )
                    link(above, target, area.value)
                }
                for device in area.devices {
                    link(target, device.id, device.value)
                }
            }
        }
    }

    /// `_getDeviceSections`: the devices others are part of before those that are part of them.
    private static func sections(of devices: [Node], parents: [String: String]) -> [[Node]] {
        let parentIds = Set(parents.values)
        let first = devices.filter { parentIds.contains($0.id) && parents[$0.id] == nil }
        guard !first.isEmpty else {
            return [devices]
        }
        let firstIds = Set(first.map(\.id))
        return [first] + sections(
            of: devices.filter { !firstIds.contains($0.id) },
            parents: parents.filter { !firstIds.contains($0.value) }
        )
    }

    // MARK: - Drawing

    /// The diagram, as `ha-sankey-chart` draws it: without what is nothing, each column in the order of what
    /// leads to it, and no link larger than what is left of its ends.
    var sankey: EnergySankey {
        let drawn = nodes.filter { $0.node.value > 0 }
        var columns: [[Node]] = []
        for place in Set(drawn.map(\.place)).sorted() {
            let column = drawn.filter { $0.place == place }.map(\.node)
            columns.append(columns.isEmpty ? column : ordered(column, after: columns))
        }
        let values = Dictionary(drawn.map { ($0.node.id, $0.node.value) }, uniquingKeysWith: { first, _ in first })
        var usedIn: [String: Double] = [:]
        var usedOut: [String: Double] = [:]
        let sized = links.compactMap { link -> EnergySankey.Link? in
            guard let source = values[link.source], let target = values[link.target] else {
                return nil
            }
            let left = min(source - (usedOut[link.source] ?? 0), target - (usedIn[link.target] ?? 0))
            let value = min(link.value ?? left, left)
            usedOut[link.source, default: 0] += value
            usedIn[link.target, default: 0] += value
            return value > 0 ? EnergySankey.Link(source: link.source, target: link.target, value: value) : nil
        }
        return EnergySankey(columns: columns, links: sized)
    }

    private func ordered(_ column: [Node], after columns: [[Node]]) -> [Node] {
        column.enumerated().map { offset, node in
            (offset: offset, node: node, parent: parentPosition(of: node.id, in: columns))
        }.sorted { first, second in
            switch (first.parent, second.parent) {
            case let (first?, second?) where first != second: first < second
            // What nothing leads to goes last.
            case (_?, nil): true
            case (nil, _?): false
            default: first.offset < second.offset
            }
        }.map(\.node)
    }

    /// How far down what leads to a node is, on average, the columns before the last counted as under it.
    private func parentPosition(of id: String, in columns: [[Node]]) -> Double? {
        let positions = links.filter { $0.target == id }.compactMap { link -> Int? in
            var offset = 0
            for column in columns.reversed() {
                if let index = column.firstIndex(where: { $0.id == link.source }) {
                    return offset + index
                }
                offset += column.count
            }
            return nil
        }
        return positions.isEmpty ? nil : Double(positions.reduce(0, +)) / Double(positions.count)
    }
}
