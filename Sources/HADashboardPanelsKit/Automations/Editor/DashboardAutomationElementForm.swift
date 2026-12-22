import HADashboardUIKit
import SwiftUI

/// The form of a trigger, condition or action of a type the editors know: its fields, each with
/// the control its value takes, and the lists of elements it holds (an `and`'s conditions, an
/// `if`'s branches), which open the same editors. What the form does not show of the element
/// stays as it was written.
struct DashboardAutomationElementForm<Host: DashboardAutomationsHost>: View {
    @Environment(\.dashboardAutomationsStrings) private var strings
    @ObservedObject var host: Host
    let kind: AutomationElementKind
    @Binding var value: HADashboardValue
    let isReadOnly: Bool

    var body: some View {
        let element = AutomationElement(kind: kind, value: value)
        let fields = AutomationElementForm.fields(for: element)
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
            if !fields.isEmpty {
                DashboardFormView(
                    fields: fields,
                    data: DashboardAutomationBindings.form($value),
                    isDisabled: isReadOnly,
                    label: { field, _ in
                        strings.elements.fieldLabel(kind: kind, type: element.typeKey, field: field.name)
                    },
                    helper: { field, _ in helper(element, field.name) },
                    localize: { key in strings.elements.optionLabels[key.replacingOccurrences(
                        of: ".options.",
                        with: "."
                    )] }
                )
            }
            switch kind {
            case .trigger: triggerParts(element)
            case .condition: conditionParts(element)
            case .action: actionParts(element)
            case .unknown: EmptyView()
            }
        }
    }

    private func helper(_ element: AutomationElement, _ field: String) -> String? {
        switch (kind, element.typeKey, field) {
        case (.trigger, "time_pattern", "seconds"): strings.elements.timePatternHelp
        case (.trigger, "webhook", "webhook_id"): strings.elements.webhookIdHelp
        default: nil
        }
    }

    private func list(_ key: String, _ kind: AutomationElementKind, _ title: String) -> some View {
        DashboardAutomationElementList(
            host: host,
            title: title,
            kind: kind,
            elements: DashboardAutomationBindings.list($value, key),
            isReadOnly: isReadOnly
        )
    }

    @ViewBuilder
    private func triggerParts(_ element: AutomationElement) -> some View {
        switch element.triggerType {
        case .list:
            list("triggers", .trigger, strings.elements.triggers)
        case .device:
            DashboardAutomationDeviceForm(host: host, kind: kind, value: $value, isReadOnly: isReadOnly)
        default:
            EmptyView()
        }
    }

    @ViewBuilder
    private func conditionParts(_ element: AutomationElement) -> some View {
        switch element.conditionType {
        case .and, .or, .not:
            list("conditions", .condition, strings.elements.conditions)
        case .device:
            DashboardAutomationDeviceForm(host: host, kind: kind, value: $value, isReadOnly: isReadOnly)
        default:
            EmptyView()
        }
    }

    @ViewBuilder
    private func actionParts(_ element: AutomationElement) -> some View {
        switch element.actionType {
        case .service:
            DashboardAutomationServiceForm(host: host, value: $value, isReadOnly: isReadOnly)
        case .checkCondition:
            // A condition among actions is edited as the condition it is.
            DashboardAutomationElementForm(
                host: host,
                kind: .condition,
                value: DashboardAutomationBindings.condition($value),
                isReadOnly: isReadOnly
            )
        case .deviceAction:
            DashboardAutomationDeviceForm(host: host, kind: kind, value: $value, isReadOnly: isReadOnly)
        case .waitForTrigger:
            list("wait_for_trigger", .trigger, strings.elements.triggers)
        case .repeat:
            DashboardAutomationRepeatForm(host: host, value: $value, isReadOnly: isReadOnly)
        case .choose:
            DashboardAutomationChooseForm(host: host, value: $value, isReadOnly: isReadOnly)
        case .if:
            list("if", .condition, strings.elements.ifHeader)
            list("then", .action, strings.elements.thenHeader)
            list("else", .action, strings.elements.elseHeader)
        case .sequence:
            list("sequence", .action, strings.elements.actions)
        case .parallel:
            list("parallel", .action, strings.elements.actions)
        default:
            EmptyView()
        }
    }
}

#Preview {
    NavigationStack {
        ScrollView {
            DashboardAutomationElementForm(
                host: DashboardPanelsPreviewHost(context: DashboardConfigPreviewFixtures.context),
                kind: .condition,
                value: .constant(["condition": "time", "after": "06:00:00", "weekday": ["mon", "tue"]]),
                isReadOnly: false
            )
            .padding()
        }
    }
    .environmentObject(DashboardConfigPreviewFixtures.context)
}
