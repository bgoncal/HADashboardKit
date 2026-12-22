import HADashboardUIKit
import PhotosUI
import SwiftUI

/// The picture of an area or a person (`ha-picture-upload`): the picture with the button that
/// clears it, or the button that picks one from the device's photos, which is uploaded to the
/// server and kept by its address. A JPEG, a PNG or a GIF is sent as it is; any other picture, as
/// the photos' own format, is sent as a JPEG. Cropping is the frontend's own dialog.
struct RegistriesPictureField<Host: DashboardRegistriesHost>: View {
    @Environment(\.registriesStrings) private var strings
    @ObservedObject var host: Host
    /// The picture's address, `nil` for none.
    @Binding var value: String?
    @State private var picked: PhotosPickerItem?
    @State private var picture: UIImage?
    @State private var isUploading = false
    @State private var failure: String?

    /// The side of the picture, and how tall the button that picks one is.
    private let side: CGFloat = 120

    var body: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
            if let failure {
                HAAlertView(failure.isEmpty ? strings.unknownError : failure, alertType: .error)
            }
            if value != nil {
                HStack(spacing: DesignSystem.Spaces.two) {
                    Group {
                        if let picture {
                            Image(uiImage: picture)
                                .resizable()
                                .scaledToFill()
                        } else {
                            Color(uiColor: .secondarySystemFill)
                        }
                    }
                    .frame(width: side, height: side)
                    .clipShape(RoundedRectangle(cornerRadius: DesignSystem.CornerRadius.one))
                    .accessibilityLabel(strings.pictureCurrent)
                    Button(strings.pictureClear) {
                        value = nil
                    }
                    .buttonStyle(.secondaryNegativeButton)
                }
            } else {
                PhotosPicker(selection: $picked, matching: .images) {
                    HStack(spacing: DesignSystem.Spaces.one) {
                        if isUploading {
                            ProgressView()
                        } else {
                            MaterialDesignIconsImage(icon: .imagePlusIcon, size: 24)
                        }
                        Text(strings.pictureAdd)
                    }
                    .frame(maxWidth: .infinity, minHeight: side)
                    .overlay {
                        RoundedRectangle(cornerRadius: DesignSystem.CornerRadius.one)
                            .strokeBorder(Color(uiColor: .separator), style: StrokeStyle(lineWidth: 1, dash: [4]))
                    }
                }
                .disabled(isUploading)
                HAInputHelperText(strings.pictureFormats)
            }
        }
        .task(id: value) {
            guard let value, !value.isEmpty else {
                picture = nil
                return
            }
            picture = await host.context.loadImageData(.serverPath(value)).flatMap(UIImage.init(data:))
        }
        .onChange(of: picked) { item in
            guard let item else {
                return
            }
            picked = nil
            Task { await upload(item) }
        }
    }

    private func upload(_ item: PhotosPickerItem) async {
        failure = nil
        isUploading = true
        defer { isUploading = false }
        guard let data = try? await item.loadTransferable(type: Data.self) else {
            failure = strings.pictureUnsupported
            return
        }
        var type = RegistriesPictureType(mimeType: item.supportedContentTypes.first?.preferredMIMEType)
        var body = data
        if type == .unknown, let jpeg = UIImage(data: data)?.jpegData(compressionQuality: 0.9) {
            type = .jpeg
            body = jpeg
        }
        guard let request = RegistriesPicture.upload(body, type: type) else {
            failure = strings.pictureUnsupported
            return
        }
        switch await host.registries(request) {
        case let .success(answer):
            value = RegistriesPicture.address(uploaded: answer)
        case let .failure(error):
            failure = error.message ?? ""
        }
    }
}

extension RegistriesPictureField {
    /// The picture field of a form that keeps the picture's address under `picture`, drawn under
    /// one of the form's fields.
    static func inset(host: Host, after field: String) -> RegistriesFormInset {
        RegistriesFormInset(after: field) { data in
            AnyView(RegistriesPictureField(host: host, value: Binding(
                get: { data.wrappedValue["picture"]?.stringValue },
                set: { data.wrappedValue["picture"] = $0.map(HADashboardValue.string) }
            )))
        }
    }
}

#Preview {
    RegistriesPictureField(host: DashboardRegistriesPreviewHost(), value: .constant(nil))
        .padding()
}
