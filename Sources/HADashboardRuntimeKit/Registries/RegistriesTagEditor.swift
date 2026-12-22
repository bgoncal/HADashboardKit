import Foundation

/// The tag editor (`dialog-tag-detail`): a name and, for a new tag, an id of the user's own when
/// they ask for one.
public enum RegistriesTagEditor {
    /// The name, and for a new tag the choice of a custom id with its field, shown once chosen.
    public static func fields(isNew: Bool) -> [HADashboardFormField] {
        var fields = [
            HADashboardFormField(name: "name", kind: .selector(.text(HADashboardTextSelector())), isRequired: true),
        ]
        if isNew {
            fields.append(HADashboardFormField(name: "use_custom_id", kind: .selector(.boolean)))
            fields.append(HADashboardFormField(
                name: "tag_id",
                kind: .selector(.text(HADashboardTextSelector(autocomplete: "off"))),
                visible: ["field": "use_custom_id", "value": true]
            ))
        }
        return fields
    }

    public static func labels(_ strings: RegistriesStrings) -> [String: String] {
        ["name": strings.tagName, "use_custom_id": strings.tagUseCustomId, "tag_id": strings.tagId]
    }

    public static func helpers(_ strings: RegistriesStrings) -> [String: String] {
        ["tag_id": strings.tagCustomIdWarning]
    }

    public static func data(of tag: ConfigTag?) -> [String: HADashboardValue] {
        var data: [String: HADashboardValue] = [:]
        data["name"] = tag?.name.map(HADashboardValue.string)
        return data
    }

    /// Creates the tag, or renames the one with an id. Only the name is sent, as the dialog does.
    /// A new tag always goes with an id, which the server requires: the custom one when it was
    /// asked for and written, else one made here, a random UUID as the server's own tags have.
    ///
    /// - Parameter generatedId: The id a new tag gets when the user chose none.
    public static func request(
        _ data: [String: HADashboardValue],
        tagId: String?,
        generatedId: @autoclosure () -> String = UUID().uuidString.lowercased()
    ) -> RegistriesServerRequest {
        let values: [String: HADashboardValue] = ["name": .string(RegistriesFormValues.text(data["name"]))]
        if let tagId {
            return .updateTag(tagId: tagId, changes: values)
        }
        let customId = RegistriesFormValues.text(data["tag_id"])
        let usesCustomId = data["use_custom_id"]?.boolValue == true && !customId.isEmpty
        return .createTag(tagId: usesCustomId ? customId : generatedId(), values: values)
    }

    /// What a tag's QR code holds: the address of Home Assistant's tag page with its id.
    public static func qrCodeData(tagId: String) -> String {
        "https://www.home-assistant.io/tag/\(tagId)"
    }
}
