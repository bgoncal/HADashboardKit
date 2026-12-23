#if os(tvOS)
import SwiftUI

/// An entity on the whole screen: what it is and what it is doing on one side, what can be done to
/// it on the other.
public struct TVEntityDetailsView: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.tvDashboardStrings) private var strings
    @ObservedObject private var entity: DashboardEntityObservable

    private let theme: ResolvedTheme

    public init(entity: DashboardEntityObservable, theme: ResolvedTheme) {
        self.entity = entity
        self.theme = theme
    }

    public var body: some View {
        HStack(spacing: 100) {
            TVEntitySummaryView(entity: entity)
                .frame(maxWidth: .infinity)
            if !controls.isEmpty {
                GeometryReader { proxy in
                    ScrollView {
                        VStack(spacing: TVDashboardMetrics.cardSpacing) {
                            ForEach(controls) { control in
                                TVEntityControlView(control: control, entityId: entity.entityId)
                            }
                        }
                        // Room for the focused control to grow.
                        .padding(40)
                        // In the middle of the screen when they are few, scrolling when they are many.
                        .frame(maxWidth: .infinity, minHeight: proxy.size.height)
                    }
                    .scrollClipDisabled()
                }
                .frame(maxWidth: .infinity)
                .focusSection()
            }
        }
        .padding(.horizontal, TVDashboardMetrics.horizontalMargin)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background { TVDashboardBackground() }
        .environment(\.dashboardTheme, theme)
    }

    private var controls: [TVEntityControl] {
        guard let state = entity.entity else {
            return []
        }
        return TVEntityControls(presenter: context.presenter, dashboardStrings: context.strings, strings: strings)
            .controls(for: state)
    }
}

#Preview {
    TVEntityDetailsView(
        entity: TVDashboardPreviewFixtures.context.states.observable(for: "light.ceiling"),
        theme: .dark
    )
    .environmentObject(TVDashboardPreviewFixtures.context)
}
#endif
