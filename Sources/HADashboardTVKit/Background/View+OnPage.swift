#if os(tvOS)
import SwiftUI

extension EnvironmentValues {
    /// Whether the page has a darkened picture behind it.
    @Entry var tvIsOverPicture = false
}

extension View {
    /// Draws what is on the page itself rather than on a card, a section's title for one: light where there
    /// is a picture behind it, on a light theme too.
    func onPage() -> some View {
        modifier(TVOnPageModifier())
    }
}

private struct TVOnPageModifier: ViewModifier {
    @Environment(\.tvIsOverPicture) private var isOverPicture
    @Environment(\.dashboardTheme) private var theme

    func body(content: Content) -> some View {
        content
            .environment(\.dashboardTheme, isOverPicture ? .dark : theme)
    }
}
#endif
