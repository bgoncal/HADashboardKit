import Foundation

/// The floor editor (`dialog-floor-registry-detail`): its fields, what it starts with, and what it
/// sends, the areas it moves onto or off the floor among it.
public enum RegistriesFloorEditor {
    /// Name, level, icon, the areas on the floor and the aliases, in the dialog's order.
    public static func fields(_ strings: RegistriesStrings = RegistriesStrings()) -> [HADashboardFormField] {
        [
            HADashboardFormField(name: "name", kind: .selector(.text(HADashboardTextSelector())), isRequired: true),
            HADashboardFormField(
                name: "level",
                kind: .selector(.number(HADashboardNumberSelector(step: 1, mode: .box)))
            ),
            HADashboardFormField(name: "icon", kind: .selector(.icon(placeholder: nil))),
            HADashboardFormField(
                name: "areas",
                kind: .selector(.area(HADashboardPlaceSelector(isMultiple: true)))
            ),
            HADashboardFormField(
                name: "aliases_section",
                kind: .expandable(
                    fields: [
                        HADashboardFormField(
                            name: "aliases",
                            kind: .selector(.text(HADashboardTextSelector(isMultiple: true)))
                        ),
                    ],
                    title: strings.floorAliases,
                    icon: nil,
                    isExpanded: true,
                    flatten: true
                )
            ),
        ]
    }

    public static func labels(_ strings: RegistriesStrings) -> [String: String] {
        [
            "name": strings.floorName,
            "level": strings.floorLevel,
            "icon": strings.areaIcon,
            "areas": strings.floorAreas,
            "aliases": strings.addAlias,
        ]
    }

    public static func helpers(_ strings: RegistriesStrings) -> [String: String] {
        [
            "level": strings.floorLevelHelper,
            "areas": strings.floorAreasDescription,
            "aliases_section": strings.floorAliasesDescription,
        ]
    }

    /// What the form starts with: a floor's entry as `config/floor_registry/list` wrote it, and
    /// the areas on it.
    public static func data(of entry: HADashboardValue?, areaIds: [String]) -> [String: HADashboardValue] {
        var data = RegistriesFormValues.picking(["name", "level", "icon", "aliases"], from: entry)
        data["areas"] = .array(areaIds.map(HADashboardValue.string))
        return data
    }

    /// The floor's values as the dialog sends them: an empty icon is left out of a new floor and
    /// `null` for one that exists, and so is the level when none is written.
    public static func values(_ data: [String: HADashboardValue], isNew: Bool) -> [String: HADashboardValue] {
        var values: [String: HADashboardValue] = [
            "name": .string(RegistriesFormValues.text(data["name"])),
            "level": data["level"]?.doubleValue.map { .number($0.rounded()) } ?? .null,
            "aliases": RegistriesFormValues.list(data["aliases"]),
        ]
        let icon = RegistriesFormValues.textOrNull(data["icon"])
        if !(isNew && icon.isNull) {
            values["icon"] = icon
        }
        return values
    }

    /// Creates the floor, or updates the one with an id.
    public static func request(_ data: [String: HADashboardValue], floorId: String?) -> RegistriesServerRequest {
        if let floorId {
            return .updateFloor(floorId: floorId, changes: values(data, isNew: false))
        }
        return .createFloor(values: values(data, isNew: true))
    }

    /// What moves the areas once the floor is saved, as the areas page does after the dialog: each
    /// area added is put on the floor, each one removed is left on none.
    public static func areaRequests(
        _ data: [String: HADashboardValue],
        floorId: String,
        areasBefore: [String]
    ) -> [RegistriesServerRequest] {
        let after = RegistriesFormValues.texts(data["areas"])
        let added = after.filter { !areasBefore.contains($0) }
        let removed = areasBefore.filter { !after.contains($0) }
        return added.map { .updateArea(areaId: $0, changes: ["floor_id": .string(floorId)]) }
            + removed.map { .updateArea(areaId: $0, changes: ["floor_id": .null]) }
    }
}
