import Foundation

/// A CSS length of an element's `style`: a share of the picture, or points (`px`, or no unit).
public enum PictureElementLength: Equatable, Sendable {
    /// `50%` is `0.5`.
    case fraction(Double)
    case points(Double)

    /// Reads `50%`, `12px` or `12`; `nil` for anything else (`calc(…)`, `em`).
    public init?(css: String?) {
        guard let text = css?.trimmingCharacters(in: .whitespaces).lowercased(), !text.isEmpty else {
            return nil
        }
        if text.hasSuffix("%"), let value = Double(text.dropLast()) {
            self = .fraction(value / 100)
        } else if text.hasSuffix("px"), let value = Double(text.dropLast(2)) {
            self = .points(value)
        } else if let value = Double(text) {
            self = .points(value)
        } else {
            return nil
        }
    }
}
