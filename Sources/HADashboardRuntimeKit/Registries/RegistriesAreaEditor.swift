import Foundation

/// The area editor (`dialog-area-registry-detail`): its fields, what it starts with, and what it
/// sends.
public enum RegistriesAreaEditor {
    /// Name, icon, floor and labels, then the aliases and the related sensors, each in a section
    /// that folds, in the dialog's order. The picture, which the dialog has after the labels
    /// (``pictureFollows``), is the page's to draw: its value is the picture's address.
    public static func fields(_ strings: RegistriesStrings = RegistriesStrings()) -> [HADashboardFormField] {
        [
            HADashboardFormField(name: "name", kind: .selector(.text(HADashboardTextSelector())), isRequired: true),
            HADashboardFormField(name: "icon", kind: .selector(.icon(placeholder: nil))),
            HADashboardFormField(name: "floor_id", kind: .selector(.floor(HADashboardPlaceSelector()))),
            HADashboardFormField(name: "labels", kind: .selector(.label(isMultiple: true))),
            HADashboardFormField(
                name: "aliases_section",
                kind: .expandable(
                    fields: [
                        HADashboardFormField(
                            name: "aliases",
                            kind: .selector(.text(HADashboardTextSelector(isMultiple: true)))
                        ),
                    ],
                    title: strings.areaAliases,
                    icon: nil,
                    isExpanded: true,
                    flatten: true
                )
            ),
            HADashboardFormField(
                name: "related_entities_section",
                kind: .expandable(
                    fields: [
                        sensor("temperature_entity_id", domain: "sensor", deviceClasses: ["temperature"]),
                        sensor("humidity_entity_id", domain: "sensor", deviceClasses: ["humidity"]),
                        // Core accepts only these device classes for an area's occupancy entity.
                        sensor("occupancy_entity_id", domain: "binary_sensor", deviceClasses: ["motion", "occupancy"]),
                    ],
                    title: strings.areaRelatedSensors,
                    icon: nil,
                    isExpanded: true,
                    flatten: true
                )
            ),
        ]
    }

    private static func sensor(_ name: String, domain: String, deviceClasses: [String]) -> HADashboardFormField {
        HADashboardFormField(
            name: name,
            kind: .selector(.entity(HADashboardEntitySelector(
                filters: [HADashboardEntitySelectorFilter(domains: [domain], deviceClasses: deviceClasses)]
            )))
        )
    }

    /// The field the picture is drawn under.
    public static let pictureFollows = "labels"

    /// The names of the values the form keeps, as the server calls them.
    static let names = [
        "name", "icon", "floor_id", "labels", "picture", "aliases", "temperature_entity_id", "humidity_entity_id",
        "occupancy_entity_id",
    ]

    public static func labels(_ strings: RegistriesStrings) -> [String: String] {
        [
            "name": strings.areaName,
            "icon": strings.areaIcon,
            "floor_id": strings.areaFloor,
            "labels": strings.labels,
            "aliases": strings.addAlias,
            "temperature_entity_id": strings.areaTemperature,
            "humidity_entity_id": strings.areaHumidity,
            "occupancy_entity_id": strings.areaOccupancy,
        ]
    }

    public static func helpers(_ strings: RegistriesStrings) -> [String: String] {
        [
            "aliases_section": strings.areaAliasesDescription,
            "temperature_entity_id": strings.areaTemperatureDescription,
            "humidity_entity_id": strings.areaHumidityDescription,
            "occupancy_entity_id": strings.areaOccupancyDescription,
        ]
    }

    /// What the form starts with: an area's entry as `config/area_registry/list` wrote it, or a
    /// suggested name for a new one.
    public static func data(of entry: HADashboardValue?, suggestedName: String? = nil) -> [String: HADashboardValue] {
        var data = RegistriesFormValues.picking(names, from: entry)
        if entry == nil, let suggestedName {
            data["name"] = .string(suggestedName)
        }
        return data
    }

    /// The values a server older than the field does not take (the occupancy sensor came with
    /// 2027.1): they are sent only when set, or cleared from what the area had.
    static let newerNames: Set<String> = ["occupancy_entity_id"]

    /// The area's values as the dialog sends them: an empty picture, icon or floor is left out of
    /// a new area and `null` for one that exists; the sensors are `null` when none is picked.
    /// A sensor a server may not know of yet (``newerNames``) is left out unless it is picked, or
    /// taken away from an area that had one, so a server without it is not sent a key it refuses.
    ///
    /// - Parameter original: What the form started with, for an area that exists.
    public static func values(
        _ data: [String: HADashboardValue],
        isNew: Bool,
        original: [String: HADashboardValue] = [:]
    ) -> [String: HADashboardValue] {
        var values: [String: HADashboardValue] = [
            "name": .string(RegistriesFormValues.text(data["name"])),
            "labels": RegistriesFormValues.list(data["labels"]),
            "aliases": RegistriesFormValues.list(data["aliases"]),
        ]
        for name in ["picture", "icon", "floor_id"] {
            let value = RegistriesFormValues.textOrNull(data[name])
            if !(isNew && value.isNull) {
                values[name] = value
            }
        }
        for name in ["temperature_entity_id", "humidity_entity_id", "occupancy_entity_id"] {
            let value = RegistriesFormValues.textOrNull(data[name])
            let hadValue = !RegistriesFormValues.textOrNull(original[name]).isNull
            if !newerNames.contains(name) || !value.isNull || hadValue {
                values[name] = value
            }
        }
        return values
    }

    /// Creates the area, or updates the one with an id.
    public static func request(
        _ data: [String: HADashboardValue],
        areaId: String?,
        original: [String: HADashboardValue] = [:]
    ) -> RegistriesServerRequest {
        if let areaId {
            return .updateArea(areaId: areaId, changes: values(data, isNew: false, original: original))
        }
        return .createArea(values: values(data, isNew: true))
    }
}
