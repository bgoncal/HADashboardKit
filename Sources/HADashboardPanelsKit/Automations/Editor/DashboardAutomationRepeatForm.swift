import HADashboardUIKit
import SwiftUI

/// The form of a repeat action (`ha-automation-action-repeat`): how it repeats (a number of
/// times, while or until conditions hold, for each item of a list), what that takes, and the
/// actions it repeats.
struct DashboardAutomationRepeatForm<Host: DashboardAutomationsHost>: View {
    @Environment(\.dashboardAutomationsStrings) private var strings
    @ObservedObject var host: Host
    @Binding var value: HADashboardValue
    let isReadOnly: Bool

    /// The ways to repeat, by the key that says which.
    private static var types: [String] {
        ["count", "while", "until", "for_each"]
    }

    private var options: Binding<HADashboardValue> {
        DashboardAutomationBindings.object($value, "repeat")
    }

    private var type: String {
        let written = options.wrappedValue.objectValue ?? [:]
        return Self.types.first { written[$0] != nil } ?? "count"
    }

    var body: some View {
        let words = strings.elements
        let type = type
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
            HASelect(
                label: words.fieldLabel(kind: .action, type: "repeat", field: "type"),
                options: Self.types.map { HASelectOption(id: $0, title: words.optionLabels["repeat.\($0)"] ?? $0) },
                selection: Binding(get: { type }, set: change)
            )
            .disabled(isReadOnly)
            switch type {
            case "while", "until":
                DashboardAutomationElementList(
                    host: host,
                    title: words.repeatConditions,
                    kind: .condition,
                    elements: DashboardAutomationBindings.list(options, type),
                    isReadOnly: isReadOnly
                )
            case "for_each":
                DashboardAutomationYAMLField(
                    label: words.fieldLabel(kind: .action, type: "repeat", field: "for_each"),
                    value: DashboardAutomationBindings.object(options, "for_each"),
                    isDisabled: isReadOnly
                )
            default:
                DashboardSelectorView(
                    selector: .text(HADashboardTextSelector()),
                    value: DashboardAutomationBindings.field(options, "count"),
                    label: words.fieldLabel(kind: .action, type: "repeat", field: "count"),
                    isRequired: true,
                    isDisabled: isReadOnly
                )
            }
            DashboardAutomationElementList(
                host: host,
                title: words.repeatSequence,
                kind: .action,
                elements: DashboardAutomationBindings.list(options, "sequence"),
                isReadOnly: isReadOnly
            )
        }
    }

    /// Another way to repeat keeps the actions, and starts with what the frontend's editor does.
    private func change(to newType: String) {
        var written = options.wrappedValue.objectValue ?? [:]
        for key in Self.types {
            written[key] = nil
        }
        switch newType {
        case "count": written["count"] = 2
        case "for_each": written["for_each"] = []
        default: written[newType] = []
        }
        options.wrappedValue = .object(written)
    }
}

#Preview {
    NavigationStack {
        ScrollView {
            DashboardAutomationRepeatForm(
                host: DashboardPanelsPreviewHost(context: DashboardConfigPreviewFixtures.context),
                value: .constant(["repeat": ["count": 3, "sequence": [["delay": "00:00:05"]]]]),
                isReadOnly: false
            )
            .padding()
        }
    }
    .environmentObject(DashboardConfigPreviewFixtures.context)
}
