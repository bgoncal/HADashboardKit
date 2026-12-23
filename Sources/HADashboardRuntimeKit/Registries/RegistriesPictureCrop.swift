import Foundation

/// How a picture is cropped before it is uploaded (`CropOptions` of the frontend's
/// `image-cropper-dialog`).
public struct RegistriesPictureCrop: Hashable, Sendable {
    /// Whether the selection is drawn as a circle: the picture itself is kept as the square around it.
    public let isRound: Bool
    /// The width over the height of what is kept, `nil` for any.
    public let aspectRatio: Double?
    /// The quality a JPEG is written with, 0 to 1.
    public let quality: Double

    public init(isRound: Bool, aspectRatio: Double? = nil, quality: Double = Self.defaultQuality) {
        self.isRound = isRound
        self.aspectRatio = aspectRatio
        self.quality = quality
    }

    /// What a browser writes a JPEG with when it is not told.
    public static let defaultQuality = 0.92
    /// A person's picture, theirs to change or an administrator's: a square, shown round.
    public static let person = Self(isRound: true, aspectRatio: 1, quality: 0.75)
    /// An area's picture, of any shape.
    public static let area = Self(isRound: false)

    /// Whether a picture can be sent as it is: any can without an aspect ratio, else one that has
    /// it already, within a pixel.
    public func acceptsOriginal(width: Double, height: Double) -> Bool {
        guard let aspectRatio else {
            return true
        }
        guard width > 0, height > 0 else {
            return false
        }
        return width > height
            ? abs(width / aspectRatio - height) <= 1
            : abs(height * aspectRatio - width) <= 1
    }
}
