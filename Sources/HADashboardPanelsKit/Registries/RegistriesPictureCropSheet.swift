import HADashboardUIKit
import SwiftUI

/// Asks which part of a picture is kept (`image-cropper-dialog`), in a sheet: "Crop" hands back
/// the part selected, "Use original" the picture as it is, which is only offered when it already
/// has the shape asked for.
struct RegistriesPictureCropSheet: View {
    @Environment(\.registriesStrings) private var strings
    @Environment(\.dismiss) private var dismiss
    @State private var selection: RegistriesPictureSelection
    private let picture: RegistriesPickedPicture
    private let crop: RegistriesPictureCrop
    private let onDone: (Data, RegistriesPictureType) -> Void

    init(
        picture: RegistriesPickedPicture,
        crop: RegistriesPictureCrop,
        onDone: @escaping (Data, RegistriesPictureType) -> Void
    ) {
        self.picture = picture
        self.crop = crop
        self.onDone = onDone
        _selection = State(initialValue: RegistriesPictureSelection(
            bounds: picture.image?.size ?? CGSize(width: 1, height: 1),
            aspectRatio: crop.aspectRatio
        ))
    }

    var body: some View {
        NavigationStack {
            Group {
                if let image = picture.image {
                    VStack(spacing: DesignSystem.Spaces.two) {
                        RegistriesPictureCropper(image: image, isRound: crop.isRound, selection: $selection)
                        if crop.acceptsOriginal(width: image.size.width, height: image.size.height) {
                            Button(strings.pictureUseOriginal) {
                                finish(picture.original(quality: crop.quality))
                            }
                            .buttonStyle(.secondaryButton)
                        }
                    }
                } else {
                    HAAlertView(strings.pictureLoadError, alertType: .error)
                        .frame(maxHeight: .infinity, alignment: .top)
                }
            }
            .padding(DesignSystem.Spaces.two)
            .navigationTitle(strings.pictureCropTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(strings.cancel) {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(strings.pictureCrop) {
                        finish(picture.cropped(to: selection.pixels, quality: crop.quality))
                    }
                    .disabled(picture.image == nil)
                }
            }
        }
        // Moving the selection is a drag like the one that puts a sheet away.
        .interactiveDismissDisabled()
    }

    private func finish(_ file: (data: Data, type: RegistriesPictureType)?) {
        if let file {
            onDone(file.data, file.type)
        }
        dismiss()
    }
}

#Preview {
    RegistriesPictureCropSheet(
        picture: RegistriesPickedPicture(data: RegistriesPreviewFixtures.picture.pngData() ?? Data(), type: .png),
        crop: .person,
        onDone: { _, _ in }
    )
}
