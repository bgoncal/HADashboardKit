import Foundation
import HADashboardKit
import HADashboardStrategiesKit

/// Writes the cards of a section that fills itself: a port of the frontend's section strategies
/// (`device`, `entities` and `common-controls`).
@MainActor
public struct DashboardSectionGenerator {
    private let context: DashboardContext

    private var hass: HomeAssistantSnapshot {
        context.hass
    }

    private var words: DashboardFrontendWords {
        context.strings.form.words
    }

    public init(context: DashboardContext) {
        self.context = context
    }

    /// Whether a section is one a strategy writes.
    public nonisolated static func isAutomatic(_ section: HADashboardValue) -> Bool {
        section["strategy"].map { !$0.isNull } ?? false
    }

    /// A section with its cards written out, in place of the strategy that says which they are
    /// (`generateLovelaceSectionStrategy`). One without a strategy is returned as it is; `nil` for a
    /// strategy there is no port of.
    public func written(_ section: HADashboardValue) -> HADashboardValue? {
        guard Self.isAutomatic(section) else {
            return section
        }
        guard let strategy = section["strategy"], let generated = generate(strategy),
              var written = section.objectValue
        else {
            return nil
        }
        written["strategy"] = nil
        written.merge(generated.objectValue ?? [:]) { _, new in new }
        return .object(written)
    }

    /// A dashboard with the cards of its automatic sections written out. A section whose strategy
    /// there is no port of is left as it is.
    public func writingSections(of dashboard: HADashboardValue) -> HADashboardValue {
        guard let views = dashboard["views"]?.arrayValue else {
            return dashboard
        }
        return dashboard.setting("views", to: .array(views.map { view in
            guard let sections = view["sections"]?.arrayValue, sections.contains(where: Self.isAutomatic) else {
                return view
            }
            return view.setting("sections", to: .array(sections.map { written($0) ?? $0 }))
        }))
    }

    /// What a new section of a kind starts with (`getStubConfig`).
    public func stub(_ type: DashboardSectionStrategyType) -> HADashboardValue {
        switch type {
        case .commonControls:
            return ["type": .string(type.rawValue)]
        case .device:
            let shown = hass.entityIds.compactMap { hass.entities[$0] }.filter { entry in
                guard let deviceId = entry.deviceId, !entry.isHidden, hass.devices[deviceId]?.isService != true else {
                    return false
                }
                return DashboardSectionCategory.standard.contains(DashboardSectionCategory(entry: entry))
            }
            let climate = shown.first { entry in
                guard let state = hass.states[entry.entityId], state.domain == Domain.sensor.rawValue else {
                    return false
                }
                return [DeviceClass.temperature, .humidity].map(\.rawValue).contains(state.deviceClass)
            }
            return ["type": .string(type.rawValue), "device_id": HADashboardValue((climate ?? shown.first)?.deviceId)]
        case .entities:
            let area = areaWithMostLights ?? hass.areas.first?.areaId
            return [
                "type": .string(type.rawValue),
                "entity_types": [.string(Domain.light.rawValue)],
                "target": area.map { ["area_id": .string($0)] } ?? .null,
            ]
        case .unknown:
            return [:]
        }
    }

    private var areaWithMostLights: String? {
        var counts: [String: Int] = [:]
        for entityId in hass.entityIds where DashboardEntityState.domain(of: entityId) == Domain.light.rawValue {
            let place = hass.context(of: entityId)
            if place.entry?.isHidden == false, let area = place.area {
                counts[area.areaId, default: 0] += 1
            }
        }
        guard let most = counts.values.max() else {
            return nil
        }
        return hass.areas.first { counts[$0.areaId] == most }?.areaId
    }

    private func generate(_ strategy: HADashboardValue) -> HADashboardValue? {
        switch DashboardSectionStrategyType(type: strategy["type"]?.stringValue) {
        case .commonControls:
            commonControls(strategy)
        case .device:
            section(device(strategy))
        case .entities:
            section(entities(strategy))
        case .unknown:
            nil
        }
    }

    private func section(_ cards: [HADashboardValue]) -> HADashboardValue {
        ["type": "grid", "cards": .array(cards)]
    }

    private func note(_ key: String) -> HADashboardValue {
        ["type": "markdown", "content": .string(words.text("ui.panel.lovelace.strategy.\(key)"))]
    }

    private func subtitle(_ text: String) -> HADashboardValue {
        ["type": "heading", "heading_style": "subtitle", "heading": .string(text)]
    }

    // MARK: The entities used most

    private func commonControls(_ config: HADashboardValue) -> HADashboardValue {
        var heading = config["heading"] ?? .null
        if heading.isNull, let title = config["title"]?.stringValue, !title.isEmpty {
            heading = [
                "type": "heading",
                "heading": .string(title),
                "icon": config["icon"] ?? .null,
                "visibility": config["title_visibilty"] ?? .null,
            ]
        }
        let result = CommonControlsSectionStrategy.generate(
            limit: config["limit"]?.intValue ?? CommonControlsSectionStrategy.defaultLimit,
            includedEntities: config["include_entities"]?.stringArrayValue ?? [],
            excludedEntities: config["exclude_entities"]?.stringArrayValue ?? [],
            hideEmpty: config["hide_empty"]?.boolValue ?? false,
            heading: heading,
            hass: hass,
            strings: commonControlsStrings
        )
        return result.isDisabled ? result.section.setting("disabled", to: true) : result.section
    }

    private var commonControlsStrings: HomeDashboardStrings {
        var strings = HomeDashboardStrings()
        strings.commonControlsNotLoaded = words.text("ui.panel.lovelace.strategy.common_controls.not_loaded")
        strings.commonControlsNoData = words.text("ui.panel.lovelace.strategy.common_controls.no_data")
        return strings
    }

    // MARK: A device

    private func device(_ config: HADashboardValue) -> [HADashboardValue] {
        guard let deviceId = config["device_id"]?.stringValue, !deviceId.isEmpty else {
            return [note("device.no_device")]
        }
        guard let device = hass.devices[deviceId] else {
            return [note("device.device_not_found")]
        }
        let excluded = Set(config["exclude_entities"]?.stringArrayValue ?? [])
        var entries = hass.entityIds.compactMap { hass.entities[$0] }.filter {
            $0.deviceId == deviceId && !$0.isHidden && !excluded.contains($0.entityId)
        }
        entries = Self.sorted(entries) { entry in entry.name ?? "" }

        var cards: [HADashboardValue] = []
        let heading = config["heading"]?.stringValue.flatMap(DashboardSectionHeading.init(rawValue:)) ?? .device
        if heading != .none {
            let battery = battery(of: entries)
            entries.removeAll { $0.entityId == battery }
            cards.append(self.heading(device, says: heading, battery: battery))
        }

        let categories = config["categories"]?.stringArrayValue?.map { DashboardSectionCategory(rawValue: $0) }
            ?? DashboardSectionCategory.standard
        let groups = DashboardSectionCategory.offered.filter(categories.contains).compactMap { category in
            let ids = entries.filter { DashboardSectionCategory(entry: $0) == category }.map(\.entityId)
            let key = "ui.panel.lovelace.strategy.device.categories.\(category.rawValue)"
            return ids.isEmpty ? nil : (name: words.text(key), ids: ids)
        }
        let showsNames = config["group_by_category"]?.boolValue == true && groups.count > 1
        let name: HADashboardValue = ["type": "entity"]

        if config["display"]?.stringValue == "list" {
            let rows: [HADashboardValue] = groups.flatMap { group in
                (showsNames ? [["type": "section", "label": .string(group.name)]] : [])
                    + group.ids.map { ["entity": .string($0), "name": name] }
            }
            return rows.isEmpty ? cards : cards + [["type": "entities", "entities": .array(rows)]]
        }
        for group in groups {
            if showsNames {
                cards.append(subtitle(group.name))
            }
            cards += group.ids.map { ["type": "tile", "entity": .string($0), "name": name] }
        }
        return cards
    }

    private func heading(
        _ device: DashboardDevice,
        says heading: DashboardSectionHeading,
        battery: String?
    ) -> HADashboardValue {
        let area = heading == .area ? hass.area(hass.areaId(of: device))?.name : nil
        let parent = device.nextNamePart == "parent_device"
            ? device.parentDeviceId.flatMap { hass.devices[$0]?.displayName }
            : nil
        let name = device.displayName ?? words.text("ui.components.device-picker.unnamed_device")
        let isAdmin = hass.user?.isAdmin ?? false
        return [
            "type": "heading",
            "heading": .string([area, parent, name].compactMap { $0 }.joined(separator: " · ")),
            "tap_action": isAdmin
                ? ["action": "navigate", "navigation_path": .string("/config/devices/device/\(device.id)")]
                : ["action": "none"],
            "badges": .array(battery.map {
                [["type": "entity", "entity": .string($0), "tap_action": ["action": "more-info"]]]
            } ?? []),
        ]
    }

    /// The entity that says how full a device's battery is, a sensor before a binary sensor
    /// (`findBatteryEntity`).
    private func battery(of entries: [DashboardEntityRegistryEntry]) -> String? {
        let batteries = entries.compactMap { hass.states[$0.entityId] }.filter {
            $0.deviceClass == DeviceClass.battery.rawValue
        }
        return [Domain.sensor, .binarySensor].lazy
            .compactMap { domain in batteries.first { $0.domain == domain.rawValue }?.entityId }
            .first
    }

    // MARK: Kinds of entities

    private func entities(_ config: HADashboardValue) -> [HADashboardValue] {
        var cards: [HADashboardValue] = []
        if let title = config["title"]?.stringValue, !title.isEmpty {
            cards.append(["type": "heading", "heading": .string(title)])
        }
        let types = (config["entity_types"]?.stringArrayValue ?? []).map(DashboardEntityType.init(key:))
        guard let target = HADashboardTarget(value: config["target"]), !target.isEmpty, !types.isEmpty else {
            return cards + [note("entities.no_criteria")]
        }

        let ids = DashboardTargetEntities.ids(of: target.raw, in: hass).filter { entityId in
            types.contains { matches($0, entityId) } && isShown(
                entityId,
                target: target,
                includesAll: config["include_config_and_diagnostic"]?.boolValue ?? false
            )
        }
        guard !ids.isEmpty else {
            return cards + [note("entities.no_entities")]
        }
        let name = config["name"]
        let content = HADashboardEntityContent(value: name)
        let sorted = Self.sorted(ids) { entityId in
            self.name(content, entityId: entityId)
        }

        let grouping = config["group_by"]?.stringValue.flatMap(DashboardSectionGrouping.init(rawValue:)) ?? .none
        let groups = switch grouping {
        case .type: byType(sorted, types: types)
        case .area, .floor: byPlace(sorted, grouping: grouping)
        case .none, .unknown: [(name: String?.none, ids: sorted)]
        }
        for group in groups {
            if groups.count > 1, let name = group.name, !name.isEmpty {
                cards.append(subtitle(name))
            }
            cards += group.ids.map { ["type": "tile", "entity": .string($0), "name": name ?? .null] }
        }
        return cards
    }

    private func matches(_ type: DashboardEntityType, _ entityId: String) -> Bool {
        let domain = DashboardEntityState.domain(of: entityId)
        guard let state = hass.states[entityId] else {
            // Its device class is not known.
            return type.deviceClass == nil && type.domain == domain
        }
        return type.matches(domain: domain, deviceClass: state.deviceClass)
    }

    /// An entity named by the target is always shown; the others where they are neither hidden nor
    /// there to configure or to look after a device.
    private func isShown(_ entityId: String, target: HADashboardTarget, includesAll: Bool) -> Bool {
        guard !target.entityIds.contains(entityId), let entry = hass.entities[entityId] else {
            return true
        }
        guard !entry.isHidden else {
            return false
        }
        return includesAll || entry.entityCategory == nil || !Set(target.labelIds).isDisjoint(with: entry.labels)
    }

    /// What an entity is sorted by: the name its tile shows, its usual one where the tile shows none.
    private func name(_ content: HADashboardEntityContent?, entityId: String) -> String {
        let entity = context.states.entity(entityId)
        let parts = context.presenter.defaultNameParts(entityId: entityId)
        return context.presenter.text(content, defaultParts: parts, entityId: entityId, entity: entity)
            ?? context.presenter.name(entityId: entityId, entity: entity)
    }

    private func byType(_ ids: [String], types: [DashboardEntityType]) -> [(name: String?, ids: [String])] {
        let names = DashboardEntityTypeNames(context: context).names(types)
        return types.compactMap { type in
            let members = ids.filter { matches(type, $0) }
            return members.isEmpty ? nil : (names[type], members)
        }
    }

    /// In the order of the home; what is in no area or on no floor goes last.
    private func byPlace(
        _ ids: [String],
        grouping: DashboardSectionGrouping
    ) -> [(name: String?, ids: [String])] {
        let hierarchy = AreasFloorHierarchy(floors: hass.floors, areas: hass.areas)
        let places = grouping == .area
            ? hierarchy.floors.flatMap(\.areas) + hierarchy.areas
            : hierarchy.floors.map(\.id)
        var members: [String?: [String]] = [:]
        for entityId in ids {
            let place = hass.context(of: entityId)
            let id = grouping == .area ? place.area?.areaId : place.floor?.floorId
            members[id.flatMap { places.contains($0) ? $0 : nil }, default: []].append(entityId)
        }
        let groups: [(name: String?, ids: [String])] = places.compactMap { place in
            members[place].map { ids in
                (grouping == .area ? hass.area(place)?.name : hass.floor(place)?.name, ids)
            }
        }
        guard let others = members[nil] else {
            return groups
        }
        return groups + [(words.text("ui.panel.lovelace.strategy.entities.other"), others)]
    }

    /// Sorted by name, what has none first.
    private static func sorted<Item>(_ items: [Item], by name: (Item) -> String) -> [Item] {
        items.map { (item: $0, name: name($0)) }
            .sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
            .map(\.item)
    }
}
