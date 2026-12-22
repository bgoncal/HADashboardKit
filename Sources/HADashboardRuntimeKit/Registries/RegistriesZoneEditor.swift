import Foundation

/// The zone editor (`dialog-zone-detail`) and the editor of Home Assistant's own location
/// (`dialog-home-zone-detail`): their fields, what they start with, and what they send.
public enum RegistriesZoneEditor {
    /// The radius a new zone starts with, in metres.
    public static let defaultRadius: Double = 100

    /// Name, icon, where the zone is and how wide, and whether it is passive, in the dialog's
    /// order. The location is drawn on a map above its numbers by the page.
    public static let fields: [HADashboardFormField] = [
        HADashboardFormField(name: "name", kind: .selector(.text(HADashboardTextSelector())), isRequired: true),
        HADashboardFormField(name: "icon", kind: .selector(.icon(placeholder: nil))),
    ] + locationFields + [
        HADashboardFormField(name: "passive", kind: .selector(.boolean)),
    ]

    /// Where Home Assistant is and how wide its zone is: all the home zone's editor asks.
    public static let locationFields: [HADashboardFormField] = [
        coordinate("latitude", minimum: -90, maximum: 90),
        coordinate("longitude", minimum: -180, maximum: 180),
        HADashboardFormField(
            name: "radius",
            kind: .selector(.number(HADashboardNumberSelector(minimum: 0, step: nil, mode: .box, unit: "m"))),
            isRequired: true
        ),
    ]

    private static func coordinate(_ name: String, minimum: Double, maximum: Double) -> HADashboardFormField {
        HADashboardFormField(
            name: name,
            kind: .selector(.number(HADashboardNumberSelector(
                minimum: minimum,
                maximum: maximum,
                step: nil,
                mode: .box
            ))),
            isRequired: true
        )
    }

    public static func labels(_ strings: RegistriesStrings) -> [String: String] {
        [
            "name": strings.zoneName,
            "icon": strings.zoneIcon,
            "latitude": strings.zoneLatitude,
            "longitude": strings.zoneLongitude,
            "radius": strings.zoneRadius,
            "passive": strings.zonePassive,
        ]
    }

    public static func helpers(_ strings: RegistriesStrings) -> [String: String] {
        ["passive": strings.zonePassiveNote]
    }

    /// What the form starts with: a zone's own values, or for a new one Home Assistant's own
    /// place, a radius of a hundred metres and not passive.
    public static func data(
        of zone: ConfigZone?,
        home: (latitude: Double, longitude: Double)
    ) -> [String: HADashboardValue] {
        guard let zone else {
            return [
                "name": "",
                "latitude": .number(home.latitude),
                "longitude": .number(home.longitude),
                "radius": .number(defaultRadius),
                "passive": false,
            ]
        }
        var data: [String: HADashboardValue] = [
            "name": .string(zone.name),
            "latitude": .number(zone.latitude),
            "longitude": .number(zone.longitude),
            "radius": .number(zone.radius ?? defaultRadius),
            "passive": .bool(zone.isPassive),
        ]
        data["icon"] = zone.icon.map(HADashboardValue.string)
        return data
    }

    /// What is wrong with the form: an icon not written as `prefix:name`. `nil` when nothing is.
    public static func problem(_ data: [String: HADashboardValue], strings: RegistriesStrings) -> String? {
        let icon = RegistriesFormValues.text(data["icon"])
        return icon.isEmpty || icon.contains(":") ? nil : strings.zoneIconError
    }

    /// The zone's values as the dialog sends them: the form's own, the icon left out when empty.
    public static func values(_ data: [String: HADashboardValue]) -> [String: HADashboardValue] {
        var values: [String: HADashboardValue] = [
            "name": .string(data["name"]?.stringValue ?? ""),
            "latitude": .number(data["latitude"]?.doubleValue ?? 0),
            "longitude": .number(data["longitude"]?.doubleValue ?? 0),
            "radius": .number(data["radius"]?.doubleValue ?? defaultRadius),
            "passive": .bool(data["passive"]?.boolValue ?? false),
        ]
        let icon = RegistriesFormValues.text(data["icon"])
        if !icon.isEmpty {
            values["icon"] = .string(icon)
        }
        return values
    }

    /// Creates the zone, or updates the one with an id.
    public static func request(_ data: [String: HADashboardValue], zoneId: String?) -> RegistriesServerRequest {
        if let zoneId {
            return .updateZone(zoneId: zoneId, changes: values(data))
        }
        return .createZone(values: values(data))
    }

    /// Moves Home Assistant's own location: a radius left empty is a hundred metres.
    public static func homeRequest(_ data: [String: HADashboardValue]) -> RegistriesServerRequest {
        let radius = data["radius"]?.doubleValue ?? 0
        return .updateHomeZone(
            latitude: data["latitude"]?.doubleValue ?? 0,
            longitude: data["longitude"]?.doubleValue ?? 0,
            radius: radius > 0 ? radius : defaultRadius
        )
    }
}
