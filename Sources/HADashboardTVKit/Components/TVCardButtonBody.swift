#if os(tvOS)
import SwiftUI

/// The body of ``TVCardButtonStyle``: a view of its own because a style cannot read whether its
/// button has focus.
struct TVCardButtonBody: View {
    @Environment(\.isFocused) private var isFocused
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dashboardTheme) private var theme

    let configuration: ButtonStyleConfiguration
    let fill: Color?
    let cornerRadius: CGFloat

    var body: some View {
        configuration.label
            .environment(\.isCardFocused, isFocused)
            .background(
                isFocused ? Color.white : fill ?? theme.color(.card),
                in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            )
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            // What fills its card with a picture has no background to turn light.
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(.white.opacity(isFocused ? 1 : 0), lineWidth: 5)
            }
            .scaleEffect(scale)
            .shadow(color: .black.opacity(isFocused ? 0.45 : 0), radius: 24, y: 16)
            .animation(reduceMotion ? nil : .easeOut(duration: 0.18), value: isFocused)
            .animation(reduceMotion ? nil : .easeOut(duration: 0.1), value: configuration.isPressed)
    }

    private var scale: CGFloat {
        guard isFocused, !reduceMotion else {
            return 1
        }
        return configuration.isPressed ? 1 : TVDashboardMetrics.focusedScale
    }
}

#Preview {
    Button("A card") {}
        .buttonStyle(TVCardButtonStyle())
}
#endif
