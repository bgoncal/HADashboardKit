import Foundation

/// The person editor (`dialog-person-detail`): a name, a picture and the devices that say where
/// the person is. Whether the person can log in is the users page's work here.
public enum RegistriesPersonEditor {
    /// Name, picture (its address), and the device trackers.
    public static let fields: [HADashboardFormField] = [
        HADashboardFormField(name: "name", kind: .selector(.text(HADashboardTextSelector())), isRequired: true),
        HADashboardFormField(name: "picture", kind: .selector(.text(HADashboardTextSelector(type: .url)))),
        HADashboardFormField(
            name: "device_trackers",
            kind: .selector(.entity(HADashboardEntitySelector(
                isMultiple: true,
                filters: [HADashboardEntitySelectorFilter(domains: ["device_tracker"])]
            )))
        ),
    ]

    public static func labels(_ strings: RegistriesStrings) -> [String: String] {
        ["name": strings.personName, "picture": strings.personPicture, "device_trackers": strings.personTrackDevice]
    }

    public static func helpers(_ strings: RegistriesStrings) -> [String: String] {
        ["picture": strings.areaPictureHelper, "device_trackers": strings.personDeviceTrackersIntro]
    }

    public static func data(of person: ConfigPerson?) -> [String: HADashboardValue] {
        var data: [String: HADashboardValue] = [:]
        data["name"] = person.map { .string($0.name) }
        data["picture"] = person?.picture.map(HADashboardValue.string)
        data["device_trackers"] = .array((person?.deviceTrackers ?? []).map(HADashboardValue.string))
        return data
    }

    /// The person's values as the dialog sends them: all four, the user they log in as kept as it
    /// is.
    public static func values(_ data: [String: HADashboardValue], userId: String?) -> [String: HADashboardValue] {
        [
            "name": .string(RegistriesFormValues.text(data["name"])),
            "device_trackers": RegistriesFormValues.list(data["device_trackers"]),
            "user_id": userId.map(HADashboardValue.string) ?? .null,
            "picture": RegistriesFormValues.textOrNull(data["picture"]),
        ]
    }

    /// Creates the person, or updates the one given.
    public static func request(_ data: [String: HADashboardValue], person: ConfigPerson?) -> RegistriesServerRequest {
        if let person {
            return .updatePerson(personId: person.id, changes: values(data, userId: person.userId))
        }
        return .createPerson(values: values(data, userId: nil))
    }
}
