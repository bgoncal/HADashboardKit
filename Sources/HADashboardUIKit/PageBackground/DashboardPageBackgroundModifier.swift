import SwiftUI

/// See ``SwiftUICore/View/dashboardPageBackground(_:context:)``.
struct DashboardPageBackgroundModifier: ViewModifier {
    @Environment(\.haThemePalette) private var palette
    @Environment(\.colorScheme) private var colorScheme
    /// The pictures being asked for, or that were and could not be had, are not in it.
    @State private var loaded: [String: DashboardPagePicture] = [:]

    let background: HADashboardBackground?
    let context: DashboardContext

    func body(content: Content) -> some View {
        let page = page
        content
            .background {
                // What a page without any of it is drawn in follows the theme by itself, as it
                // always has.
                HAPageBackgroundView(
                    page.map { page in HAPageBackground(page, picture: picture) } ?? .plain
                )
                .animation(.easeOut(duration: 0.2), value: loaded.keys.count)
                .ignoresSafeArea()
            }
            .task(id: page?.pictures ?? []) {
                await load(page?.pictures ?? [])
            }
    }

    /// `nil` for the plain page: no theme and no background.
    private var page: ThemePage? {
        let palette = palette ?? HAThemeStore.current
        guard palette != nil || background != nil else {
            return nil
        }
        let theme = DashboardThemePalettes.shared.theme(of: palette).theme(isDark: colorScheme == .dark)
        return ThemePage(theme: theme, background: background)
    }

    private func picture(at address: String) -> DashboardPagePicture? {
        loaded[address] ?? DashboardPagePictures.pictures(for: context).picture(at: address)
    }

    private func load(_ addresses: [String]) async {
        let pictures = DashboardPagePictures.pictures(for: context)
        for address in addresses {
            let picture = await pictures.load(address, context: context)
            guard !Task.isCancelled else {
                return
            }
            loaded[address] = picture
        }
        loaded = loaded.filter { addresses.contains($0.key) }
    }
}
