#if os(tvOS)
import SwiftUI

/// One control of an entity's details: a button, or a value between a button that lowers it and one
/// that raises it.
struct TVEntityControlView: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dashboardTheme) private var theme
    @Environment(\.tvDashboardStrings) private var strings

    let control: TVEntityControl
    let entityId: String

    var body: some View {
        switch control.kind {
        case let .button(icon, call, isOn):
            Button {
                run(call)
            } label: {
                HStack(spacing: 24) {
                    TVCardIcon(icon: icon)
                    TVCardText(text: control.label)
                        .font(.system(size: 31, weight: .medium))
                    Spacer(minLength: 0)
                    // The colour that marks it is gone while it has focus.
                    if isOn {
                        TVCardIcon(icon: .checkIcon)
                    }
                }
                .padding(TVDashboardMetrics.cardPadding)
            }
            .buttonStyle(TVCardButtonStyle(fill: isOn ? theme.color(.primary) : nil))
            .accessibilityAddTraits(isOn ? .isSelected : [])
        case let .stepper(value, decrease, increase):
            HStack(spacing: 28) {
                step(.minusIcon, "\(control.label), \(strings.decrease)", decrease)
                VStack(spacing: 4) {
                    TVCardText(text: control.label, isSecondary: true)
                        .font(.system(size: 25))
                    TVCardText(text: value)
                        .font(.system(size: 38, weight: .semibold).monospacedDigit())
                }
                .frame(maxWidth: .infinity)
                step(.plusIcon, "\(control.label), \(strings.increase)", increase)
            }
        }
    }

    /// At its end a value keeps its button, which does nothing: taking it away would move the focus
    /// from under the thumb.
    private func step(_ icon: MaterialDesignIcons, _ label: String, _ call: TVEntityControl.Call?) -> some View {
        Button {
            call.map(run)
        } label: {
            TVCardIcon(icon: icon)
                .opacity(call == nil ? 0.3 : 1)
                .frame(width: 130, height: TVDashboardMetrics.rowHeight)
        }
        .buttonStyle(TVCardButtonStyle())
        .accessibilityLabel(label)
    }

    private func run(_ call: TVEntityControl.Call) {
        context.callService(domain: call.domain, service: call.service, entityId: entityId, data: call.data)
    }
}

#Preview {
    TVEntityControlView(
        control: TVEntityControl(
            id: "volume",
            label: "Volume",
            kind: .stepper(value: "40%", decrease: nil, increase: nil)
        ),
        entityId: "media_player.speaker"
    )
    .padding(80)
    .environmentObject(TVDashboardPreviewFixtures.context)
}
#endif
