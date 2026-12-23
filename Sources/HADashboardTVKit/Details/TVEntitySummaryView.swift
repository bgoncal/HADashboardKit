#if os(tvOS)
import SwiftUI

/// What an entity is and what it is doing, large: its picture or icon, its name and its state.
struct TVEntitySummaryView: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dashboardTheme) private var theme
    @ObservedObject var entity: DashboardEntityObservable
    @State private var picture: UIImage?

    private static let cameraInterval: Duration = .seconds(2)

    var body: some View {
        let presenter = context.presenter
        let state = entity.entity
        let color = theme.color(presenter.themedColor(entity: state))
        VStack(spacing: 28) {
            if let picture {
                Image(uiImage: picture)
                    .resizable()
                    .scaledToFit()
                    .frame(maxHeight: 560)
                    .clipShape(RoundedRectangle(cornerRadius: TVDashboardMetrics.cornerRadius, style: .continuous))
            } else {
                MaterialIcon(icon: presenter.icon(entityId: entity.entityId, entity: state), size: 150)
                    .foregroundStyle(color)
                    .frame(width: 260, height: 260)
                    .background(color.opacity(0.2), in: Circle())
            }
            VStack(spacing: 10) {
                TVCardText(text: presenter.name(entityId: entity.entityId, entity: state))
                    .font(.system(size: 48, weight: .bold))
                    .multilineTextAlignment(.center)
                TVCardText(
                    text: presenter.text(
                        nil,
                        defaultParts: DashboardEntityPresenter.defaultStateParts(
                            forDomain: DashboardEntityState.domain(of: entity.entityId)
                        ),
                        entityId: entity.entityId,
                        entity: state
                    ) ?? "",
                    isSecondary: true
                )
                .font(.system(size: 36))
                if let playing {
                    TVCardText(text: playing)
                        .font(.system(size: 31))
                        .multilineTextAlignment(.center)
                }
            }
        }
        .serverPicture(source, refreshedEvery: isCamera ? Self.cameraInterval : nil, into: $picture)
    }

    private var isCamera: Bool {
        DashboardEntityState.domain(of: entity.entityId) == Domain.camera.rawValue
    }

    private var source: DashboardImageSource? {
        if isCamera {
            return .camera(entityId: entity.entityId)
        }
        return (entity.entity?.attributes.dictionary["entity_picture"] as? String).map(DashboardImageSource.serverPath)
    }

    /// What a media player plays, and who it is by.
    private var playing: String? {
        guard let attributes = entity.entity?.attributes.dictionary,
              let title = MediaPlayerPresentation.title(attributes["media_title"] as? String) else {
            return nil
        }
        let line = MediaPlayerPresentation.description(attributes: attributes)
        return line.isEmpty ? title : "\(title)\n\(line)"
    }
}

#Preview {
    TVEntitySummaryView(entity: TVDashboardPreviewFixtures.context.states.observable(for: "media_player.speaker"))
        .environmentObject(TVDashboardPreviewFixtures.context)
}
#endif
