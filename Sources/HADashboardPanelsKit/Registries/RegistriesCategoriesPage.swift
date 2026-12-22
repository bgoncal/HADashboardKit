import HADashboardUIKit
import SwiftUI

/// The categories of one of the settings' lists (automations, scenes, scripts, helpers) with the
/// category dialog (`dialog-category-registry-detail`): a category opens its editor, the bar's
/// plus makes a new one, and the editor deletes after asking, as the lists' filter does.
public struct RegistriesCategoriesPage<Host: DashboardRegistriesHost>: View {
    @Environment(\.registriesStrings) private var strings
    @ObservedObject private var host: Host
    @State private var editing: RegistriesEditorTarget<ConfigCategory>?
    @State private var reloadToken = 0
    private let scope: ConfigCategoryScope

    public init(host: Host, scope: ConfigCategoryScope) {
        self.host = host
        self.scope = scope
    }

    public var body: some View {
        RegistriesListPage(
            title: strings.categoriesTitle,
            reloadToken: reloadToken,
            load: { await host.config(.categories(scope: scope), ConfigCategory.list(from:)) },
            content: { categories in
                Section(strings.categoryScope(scope)) {
                    if categories.isEmpty {
                        DashboardConfigEmptyRow(text: strings.categoriesNone)
                    }
                    ForEach(categories) { category in
                        RegistriesRowButton(
                            title: category.name,
                            action: { editing = .existing(id: category.categoryId, category) },
                            icon: { DashboardConfigIcon(named: category.icon, fallback: .tagIcon) }
                        )
                    }
                }
            }
        )
        .toolbar {
            RegistriesAddButton(title: strings.categoryAdd) { editing = .new }
        }
        .registriesSheet(host: host, item: $editing) { target in
            editor(target.item)
        }
    }

    private func editor(_ category: ConfigCategory?) -> some View {
        RegistriesFormPage(
            host: host,
            title: category == nil ? strings.categoryCreate : strings.categoryEdit,
            fields: RegistriesCategoryEditor.fields,
            data: RegistriesCategoryEditor.data(of: category),
            labels: RegistriesCategoryEditor.labels(strings),
            saveTitle: category == nil ? strings.add : strings.save,
            needsChange: category != nil,
            save: { data in
                let request = RegistriesCategoryEditor.request(data, scope: scope, categoryId: category?.categoryId)
                return await host.registriesError(request).map { $0.isEmpty ? strings.categoryUnknownError : $0 }
            },
            deletion: category.map { category in
                RegistriesDeletion(
                    button: strings.categoryDelete,
                    title: strings.categoryDeleteTitle,
                    text: strings.categoryDeleteText,
                    confirm: strings.delete,
                    run: {
                        await host.registriesError(.deleteCategory(scope: scope, categoryId: category.categoryId))
                    }
                )
            },
            onDone: { reloadToken += 1 }
        )
    }
}

#Preview {
    NavigationStack {
        RegistriesCategoriesPage(host: DashboardRegistriesPreviewHost(), scope: .automation)
    }
}
