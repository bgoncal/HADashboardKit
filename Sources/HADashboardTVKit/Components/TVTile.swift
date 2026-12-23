#if os(tvOS)
import SwiftUI

/// The shape most cards take on a television: an icon in a circle of its colour, a name, and a line
/// about it. Selecting it runs its action.
struct TVTile: View {
    let icon: MaterialDesignIcons
    let color: Color
    let primary: String
    var secondary: String?
    var picture: UIImage?
    /// Washes the whole tile in its colour, for what should catch the eye.
    var isHighlighted = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 20) {
                symbol
                VStack(alignment: .leading, spacing: 4) {
                    TVCardText(text: primary)
                        .font(.system(size: 29, weight: .medium))
                        .lineLimit(2)
                    if let secondary {
                        TVCardText(text: secondary, isSecondary: true)
                            .font(.system(size: 25))
                            .lineLimit(1)
                    }
                }
                Spacer(minLength: 0)
            }
            .padding(.horizontal, TVDashboardMetrics.cardPadding)
            .frame(maxWidth: .infinity, minHeight: TVDashboardMetrics.rowHeight)
        }
        .buttonStyle(TVCardButtonStyle(fill: isHighlighted ? color.opacity(0.3) : nil))
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder private var symbol: some View {
        let size = TVDashboardMetrics.iconCircle
        if let picture {
            Image(uiImage: picture)
                .resizable()
                .scaledToFill()
                .frame(width: size, height: size)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        } else {
            MaterialIcon(icon: icon)
                .foregroundStyle(color)
                .frame(width: size, height: size)
                .background(color.opacity(0.2), in: Circle())
        }
    }
}

#Preview {
    HStack(spacing: 28) {
        TVTile(icon: .lightbulbIcon, color: .yellow, primary: "Ceiling light", secondary: "60%", action: {})
        TVTile(icon: .lockIcon, color: .green, primary: "Front door", secondary: "Locked", action: {})
    }
    .padding(80)
}
#endif
