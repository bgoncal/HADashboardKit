import HADashboardRuntimeKit
import HADashboardUIKit
import SwiftUI

/// The fields of one tab of a visual editor. What they change is written into the configuration, which
/// keeps everything no field shows.
struct DashboardConfigFormContent: View {
    @Environment(\.dashboardAutomationsStrings) private var automations
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject var model: DashboardConfigEditorModel
    @Binding var value: HADashboardValue
    let form: DashboardConfigForm
    let tab: DashboardConfigFormTabKind

    var body: some View {
        let words = DashboardConfigFormWords(form: form, words: context.strings.form.words)
        DashboardFormView(
            fields: form.tab(tab)?.fields ?? [],
            data: Binding(
                get: { (try? model.form(for: value).get())?.data ?? [:] },
                set: { value = model.applying($0, to: value) }
            ),
            formContext: model.surroundings,
            label: { field, _ in automationLabel(field) ?? words.label(field) },
            helper: { field, _ in words.helper(field) },
            localize: { automationOption($0) ?? words.localize($0) }
        )
    }

    /// The type of a condition the automations have a form for too, whose words are theirs.
    private var automationType: String? {
        guard model.kind == .condition, model.surroundings[DashboardConditionConversion.filterKey] == nil else {
            return nil
        }
        let type = DashboardConditionType(value)
        return [.state, .numericState, .template, .sun, .zone].contains(type) ? type.rawValue : nil
    }

    private func automationLabel(_ field: HADashboardFormField) -> String? {
        automationType.map { automations.elements.fieldLabel(kind: .condition, type: $0, field: field.name) }
    }

    private func automationOption(_ key: String) -> String? {
        guard automationType != nil else {
            return nil
        }
        return automations.elements.optionLabels[key.replacingOccurrences(of: ".options.", with: ".")]
    }
}
