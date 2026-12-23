import SwiftUI

/// How the native home's screens show their title: large, at the leading edge of the bar, with the
/// bar's buttons (the user's picture, then the menu) at its trailing edge, and under it the line
/// the host has for every screen (`\.dashboardBarSubtitle`), if any. The content goes on
/// under the bar, which is no more than a soft blur at its edge, or a solid bar where the screen
/// asks for one.
///
/// Where the host has buttons for the leading edge (`\.dashboardBarHasLeadingItems`), the title is
/// the standard one in the middle, which leaves them their place.
public struct DashboardBarStyle: ViewModifier {
    /// Whether the top bar is solid, with a hard edge, rather than a soft blur.
    public var isSolid = false
    @Environment(\.dashboardBarSubtitle) private var subtitle
    @Environment(\.dashboardBarHasLeadingItems) private var hasLeadingItems

    public func body(content: Content) -> some View {
        if #available(iOS 26.0, *) {
            content
                .toolbarTitleDisplayMode(hasLeadingItems ? .inline : .inlineLarge)
                // Always there, empty when there is nothing to say: a line that came and went
                // by changing what the screen is made of would start the screen afresh.
                .navigationSubtitle(Text(verbatim: Self.subtitleText(subtitle)))
                .scrollEdgeEffectStyle(isSolid ? .hard : .soft, for: .top)
                .scrollEdgeEffectStyle(.soft, for: .bottom)
        } else if #available(iOS 17.0, *) {
            content.toolbarTitleDisplayMode(hasLeadingItems ? .inline : .inlineLarge)
        } else {
            content.navigationBarTitleDisplayMode(.inline)
        }
    }
}

extension DashboardBarStyle {
    /// What the bar is given as its subtitle: the host's line, or nothing.
    static func subtitleText(_ subtitle: String?) -> String {
        subtitle ?? ""
    }
}

public extension View {
    /// Gives a screen of the native home its bar: see ``DashboardBarStyle``.
    ///
    /// - Parameter isSolid: a solid top bar instead of a soft blur.
    func dashboardBarStyle(isSolid: Bool = false) -> some View {
        modifier(DashboardBarStyle(isSolid: isSolid))
    }
}

#Preview {
    NavigationStack {
        ScrollView {
            Color.blue.frame(height: 2000)
        }
        .navigationTitle("Overview")
        .dashboardBarStyle()
    }
}

#Preview("Leading items") {
    NavigationStack {
        ScrollView {
            Color.blue.frame(height: 2000)
        }
        .navigationTitle("Kitchen")
        .dashboardBarStyle()
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button("Close", systemImage: "xmark") {}
            }
        }
    }
    .environment(\.dashboardBarHasLeadingItems, true)
}
