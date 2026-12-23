import Foundation

/// The picture of an area or a person, as the frontend's picture field uploads it and writes its
/// address (`ha-picture-upload`, `src/data/image_upload.ts`).
public enum RegistriesPicture {
    /// The side of the thumbnail a picture's address asks for, in pixels.
    public static let size = 512
    /// The largest picture the server takes, in bytes (`image_upload`'s 10 MB).
    public static let maximumByteCount = 10 * 1024 * 1024

    /// Uploads a picture, `nil` for one that is not a JPEG, a PNG or a GIF.
    public static func upload(_ data: Data, type: RegistriesPictureType) -> RegistriesServerRequest? {
        type.fileName.map { .uploadImage(data: data, fileName: $0, contentType: type.rawValue) }
    }

    /// The address a picture is kept under once uploaded, from the server's answer to the upload:
    /// `generateImageThumbnailUrl`.
    public static func address(uploaded answer: HADashboardValue) -> String? {
        answer["id"]?.stringValue.map { "/api/image/serve/\($0)/\(size)x\(size)" }
    }
}
