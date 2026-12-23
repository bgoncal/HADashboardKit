import HADashboardUIKit
import SwiftUI

/// A picture with the part of it that is kept (`cropper-canvas`): the rest is dimmed. The
/// selection is dragged to move it, and its corners to resize it, or its edges too when it may
/// have any shape. VoiceOver makes it larger or smaller instead.
struct RegistriesPictureCropper: View {
    @Environment(\.registriesStrings) private var strings
    /// The picture, a point to a pixel.
    let image: UIImage
    let isRound: Bool
    @Binding var selection: RegistriesPictureSelection
    /// The selection as the drag found it.
    @State private var dragged: RegistriesPictureSelection?

    /// How large what is dragged is around a handle.
    private static let touchSide: CGFloat = 44
    private static let handleSide: CGFloat = 14
    /// How small the selection gets, on screen.
    private static let minimumSide: CGFloat = 50
    private static let space = "picture-cropper"

    var body: some View {
        GeometryReader { geometry in
            let scale = min(
                geometry.size.width / max(selection.bounds.width, 1),
                geometry.size.height / max(selection.bounds.height, 1)
            )
            let size = CGSize(width: selection.bounds.width * scale, height: selection.bounds.height * scale)
            let rect = CGRect(
                x: selection.rect.minX * scale,
                y: selection.rect.minY * scale,
                width: selection.rect.width * scale,
                height: selection.rect.height * scale
            )
            ZStack(alignment: .topLeading) {
                Image(uiImage: image)
                    .resizable()
                    .frame(width: size.width, height: size.height)
                    .accessibilityHidden(true)
                shade(around: rect, in: size)
                outline
                    .frame(width: rect.width, height: rect.height)
                    .contentShape(Rectangle())
                    .gesture(drag(scale: scale) { $0.moved(by: $1) })
                    .accessibilityElement()
                    .accessibilityLabel(strings.pictureCropTitle)
                    .accessibilityAdjustableAction { direction in
                        let minimum = Self.minimumSide / scale
                        switch direction {
                        case .increment: selection = selection.scaled(by: 1.1, minimumSide: minimum)
                        case .decrement: selection = selection.scaled(by: 1 / 1.1, minimumSide: minimum)
                        @unknown default: break
                        }
                    }
                    .offset(x: rect.minX, y: rect.minY)
                ForEach(handles, id: \.self) { handle in
                    self.handle(handle, on: rect, scale: scale)
                }
            }
            .frame(width: size.width, height: size.height)
            .coordinateSpace(name: Self.space)
            .position(x: geometry.size.width / 2, y: geometry.size.height / 2)
        }
    }

    /// Only a corner keeps the shape of a selection that has one.
    private var handles: [RegistriesPictureHandle] {
        RegistriesPictureHandle.allCases.filter { selection.aspectRatio == nil || $0.isCorner }
    }

    private func shade(around rect: CGRect, in size: CGSize) -> some View {
        Path { path in
            path.addRect(CGRect(origin: .zero, size: size))
            if isRound {
                path.addEllipse(in: rect)
            } else {
                path.addRect(rect)
            }
        }
        .fill(Color.black.opacity(0.5), style: FillStyle(eoFill: true))
        .allowsHitTesting(false)
    }

    private var outline: some View {
        ZStack {
            Rectangle()
                .strokeBorder(Color.white.opacity(isRound ? 0.5 : 1), lineWidth: 1)
            if isRound {
                Ellipse()
                    .strokeBorder(Color.white, lineWidth: 1)
            }
        }
    }

    private func handle(_ handle: RegistriesPictureHandle, on rect: CGRect, scale: CGFloat) -> some View {
        Circle()
            .fill(Color.white)
            .overlay {
                Circle()
                    .strokeBorder(Color.haPrimary, lineWidth: 2)
            }
            .frame(width: Self.handleSide, height: Self.handleSide)
            .frame(width: Self.touchSide, height: Self.touchSide)
            .contentShape(Rectangle())
            .gesture(drag(scale: scale) {
                $0.resized(handle, by: $1, minimumSide: Self.minimumSide / scale)
            })
            .accessibilityHidden(true)
            .position(
                x: rect.midX + handle.horizontal * rect.width / 2,
                y: rect.midY + handle.vertical * rect.height / 2
            )
    }

    /// A drag that changes the selection as it was when the drag started.
    private func drag(
        scale: CGFloat,
        change: @escaping (RegistriesPictureSelection, CGSize) -> RegistriesPictureSelection
    ) -> some Gesture {
        DragGesture(minimumDistance: 0, coordinateSpace: .named(Self.space))
            .onChanged { value in
                let start = dragged ?? selection
                dragged = start
                selection = change(start, CGSize(
                    width: value.translation.width / scale,
                    height: value.translation.height / scale
                ))
            }
            .onEnded { _ in
                dragged = nil
            }
    }
}

#Preview {
    RegistriesPictureCropper(
        image: RegistriesPreviewFixtures.picture,
        isRound: true,
        selection: .constant(RegistriesPictureSelection(bounds: CGSize(width: 1200, height: 800), aspectRatio: 1))
    )
    .padding()
}
