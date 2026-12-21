import Foundation

/// Where an element of a `picture-elements` card sits and how it looks, read from its CSS `style`:
/// `left` and `top`, the point of it put there (`transform`, `translate(-50%, -50%)` unless it says
/// otherwise), and the few looks the app draws: its colour, width and icon size.
public struct PictureElementStyle: Equatable, Sendable {
    public let left: PictureElementLength?
    public let top: PictureElementLength?
    /// The point of the element at `left` and `top`, from its top left corner (0, 0) to its bottom
    /// right (1, 1): (0.5, 0.5) for the frontend's `translate(-50%, -50%)`.
    public let anchorX: Double
    public let anchorY: Double
    /// `color`, as written: a CSS colour or a theme variable.
    public let color: String?
    public let width: PictureElementLength?
    /// `--mdc-icon-size`, for icons.
    public let iconSize: Double?

    public init(_ style: [String: String]) {
        self.left = PictureElementLength(css: style["left"])
        self.top = PictureElementLength(css: style["top"])
        (self.anchorX, self.anchorY) = Self.anchor(transform: style["transform"])
        self.color = style["color"]
        self.width = PictureElementLength(css: style["width"])
        self.iconSize = style["--mdc-icon-size"].flatMap {
            if case let .points(size) = PictureElementLength(css: $0) {
                return size
            }
            return nil
        }
    }

    /// The anchor a `transform` gives: minus its `translate` in percent of the element's size.
    /// `none`, or a transform with no translate, is the top left corner; no transform at all is the
    /// frontend's default, the centre.
    static func anchor(transform: String?) -> (Double, Double) {
        guard let transform = transform?.lowercased() else {
            return (0.5, 0.5)
        }
        guard let start = transform.range(of: "translate("),
              let end = transform[start.upperBound...].firstIndex(of: ")") else {
            return (0, 0)
        }
        let values = transform[start.upperBound ..< end]
            .split(separator: ",")
            .map { PictureElementLength(css: String($0)) }
        func anchor(_ length: PictureElementLength??) -> Double {
            if case let .fraction(fraction) = length ?? nil {
                return -fraction
            }
            return 0
        }
        return (anchor(values.first), anchor(values.count > 1 ? values[1] : nil))
    }
}
