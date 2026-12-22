import Foundation

/// The kinds of picture the server takes for an area or a person (`ha-picture-upload`'s
/// `image/png, image/jpeg, image/gif`), by their MIME type. Any other is `unknown`, and refused.
public enum RegistriesPictureType: String, CaseIterable, Sendable {
    case png = "image/png"
    case jpeg = "image/jpeg"
    case gif = "image/gif"
    case unknown

    public init(mimeType: String?) {
        self = mimeType.flatMap { Self(rawValue: $0.lowercased()) } ?? .unknown
    }

    /// What a file of this kind is called when it is sent.
    public var fileName: String? {
        switch self {
        case .png: "picture.png"
        case .jpeg: "picture.jpg"
        case .gif: "picture.gif"
        case .unknown: nil
        }
    }
}
