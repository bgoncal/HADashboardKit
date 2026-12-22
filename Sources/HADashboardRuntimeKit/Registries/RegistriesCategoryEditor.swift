import Foundation

/// The category editor (`dialog-category-registry-detail`): a name and an icon.
public enum RegistriesCategoryEditor {
    public static let fields: [HADashboardFormField] = [
        HADashboardFormField(name: "name", kind: .selector(.text(HADashboardTextSelector())), isRequired: true),
        HADashboardFormField(name: "icon", kind: .selector(.icon(placeholder: nil))),
    ]

    public static func labels(_ strings: RegistriesStrings) -> [String: String] {
        ["name": strings.categoryName, "icon": strings.categoryIcon]
    }

    public static func data(of category: ConfigCategory?) -> [String: HADashboardValue] {
        var data: [String: HADashboardValue] = [:]
        data["name"] = category.map { .string($0.name) }
        data["icon"] = category?.icon.map(HADashboardValue.string)
        return data
    }

    /// The name trimmed, and the icon: left out of a new category when empty, `null` for one that
    /// exists.
    public static func values(_ data: [String: HADashboardValue], isNew: Bool) -> [String: HADashboardValue] {
        var values: [String: HADashboardValue] = ["name": .string(RegistriesFormValues.text(data["name"]))]
        let icon = RegistriesFormValues.textOrNull(data["icon"])
        if !(isNew && icon.isNull) {
            values["icon"] = icon
        }
        return values
    }

    /// Creates the category in a scope, or updates the one with an id.
    public static func request(
        _ data: [String: HADashboardValue],
        scope: ConfigCategoryScope,
        categoryId: String?
    ) -> RegistriesServerRequest {
        if let categoryId {
            return .updateCategory(scope: scope, categoryId: categoryId, changes: values(data, isNew: false))
        }
        return .createCategory(scope: scope, values: values(data, isNew: true))
    }
}
