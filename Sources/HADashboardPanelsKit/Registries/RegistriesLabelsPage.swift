import HADashboardUIKit
import SwiftUI

/// The labels page of Home Assistant's settings (`ha-config-labels`) with its label dialog
/// (`dialog-label-detail`): each label with its icon in its colour and its description; a label
/// opens its editor, the bar's plus makes a new one, and the editor deletes after asking.
public struct RegistriesLabelsPage<Host: DashboardRegistriesHost>: View {
    @Environment(\.registriesStrings) private var strings
    @ObservedObject private var host: Host
    @State private var editing: RegistriesEditorTarget<ConfigLabel>?
    @State private var reloadToken = 0

    public init(host: Host) {
        self.host = host
    }

    public var body: some View {
        RegistriesListPage(
            title: strings.labelsTitle,
            reloadToken: reloadToken,
            load: { await host.config(.labels, ConfigLabel.list(from:)) },
            content: { labels in
                Section {
                    if labels.isEmpty {
                        DashboardConfigEmptyRow(text: strings.labelsNone)
                    }
                    ForEach(labels) { label in
                        RegistriesRowButton(
                            title: label.name,
                            lines: [label.description].compactMap { $0 },
                            action: { editing = .existing(id: label.labelId, label) },
                            icon: {
                                DashboardConfigIcon(
                                    named: label.icon,
                                    fallback: .labelIcon,
                                    color: DashboardColor.color(named: label.color)
                                )
                            }
                        )
                    }
                }
            }
        )
        .toolbar {
            RegistriesAddButton(title: strings.labelCreate) { editing = .new }
        }
        .registriesSheet(host: host, item: $editing) { target in
            editor(target.item)
        }
    }

    private func editor(_ label: ConfigLabel?) -> some View {
        RegistriesFormPage(
            host: host,
            title: label.map { strings.editItem($0.name) } ?? strings.labelNew,
            fields: RegistriesLabelEditor.fields(strings),
            data: RegistriesLabelEditor.data(of: label),
            labels: RegistriesLabelEditor.labels(strings),
            saveTitle: label == nil ? strings.create : strings.update,
            needsChange: label != nil,
            save: { await host.registriesError(RegistriesLabelEditor.request($0, labelId: label?.labelId)) },
            deletion: label.map { label in
                RegistriesDeletion(
                    button: strings.delete,
                    title: strings.labelDeleteTitle,
                    text: strings.labelDeleteText(label.name),
                    confirm: strings.delete,
                    run: { await host.registriesError(.deleteLabel(labelId: label.labelId)) }
                )
            },
            onDone: { reloadToken += 1 }
        )
    }
}

#Preview {
    NavigationStack {
        RegistriesLabelsPage(host: DashboardRegistriesPreviewHost())
    }
}
