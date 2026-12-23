import Foundation

/// The part of a picture that is kept when it is cropped, in the picture's own pixels. It never
/// leaves the picture, keeps the aspect ratio it is given, and starts on the middle 80 % of it.
public struct RegistriesPictureSelection: Equatable, Sendable {
    /// The picture's size, in pixels.
    public let bounds: CGSize
    public let aspectRatio: Double?
    public private(set) var rect: CGRect

    public init(bounds: CGSize, aspectRatio: Double? = nil) {
        self.bounds = bounds
        self.aspectRatio = aspectRatio
        let size = Self.fitted(bounds, aspectRatio: aspectRatio)
        let width = size.width * Self.initialCoverage
        let height = size.height * Self.initialCoverage
        self.rect = CGRect(
            x: (bounds.width - width) / 2,
            y: (bounds.height - height) / 2,
            width: width,
            height: height
        )
    }

    /// How much of the picture is selected at first.
    public static let initialCoverage = 0.8

    /// The selection moved, stopped at the picture's sides.
    public func moved(by offset: CGSize) -> Self {
        var moved = self
        moved.rect.origin.x = min(max(rect.minX + offset.width, 0), bounds.width - rect.width)
        moved.rect.origin.y = min(max(rect.minY + offset.height, 0), bounds.height - rect.height)
        return moved
    }

    /// The selection with one of its corners or edges dragged. The opposite side stays where it
    /// is, and an edge of a selection with an aspect ratio resizes around the other axis' middle.
    ///
    /// - Parameter minimumSide: how small its sides can be, in pixels.
    public func resized(_ handle: RegistriesPictureHandle, by offset: CGSize, minimumSide: Double) -> Self {
        // How far each side can go before it meets the picture's.
        let widthRoom = room(handle.horizontal, start: rect.minX, end: rect.maxX, limit: bounds.width)
        let heightRoom = room(handle.vertical, start: rect.minY, end: rect.maxY, limit: bounds.height)
        var width = rect.width + handle.horizontal * offset.width
        var height = rect.height + handle.vertical * offset.height
        if let aspectRatio {
            // The side dragged furthest leads.
            if handle.horizontal == 0 || (handle.vertical != 0 && height * aspectRatio > width) {
                width = height * aspectRatio
            }
            let largest = min(widthRoom, heightRoom * aspectRatio)
            let smallest = min(largest, max(minimumSide, minimumSide * aspectRatio))
            width = min(max(width, smallest), largest)
            height = width / aspectRatio
        } else {
            width = min(max(width, min(minimumSide, widthRoom)), widthRoom)
            height = min(max(height, min(minimumSide, heightRoom)), heightRoom)
        }
        var resized = self
        resized.rect = CGRect(
            x: origin(handle.horizontal, start: rect.minX, end: rect.maxX, size: width),
            y: origin(handle.vertical, start: rect.minY, end: rect.maxY, size: height),
            width: width,
            height: height
        )
        return resized
    }

    /// The selection made larger or smaller around its middle, for who cannot drag its corners.
    public func scaled(by scale: Double, minimumSide: Double) -> Self {
        var width = rect.width * scale
        var height = rect.height * scale
        let shrink = min(1, bounds.width / width, bounds.height / height)
        width *= shrink
        height *= shrink
        guard width >= min(minimumSide, rect.width), height >= min(minimumSide, rect.height) else {
            return self
        }
        var scaled = self
        scaled.rect = CGRect(x: rect.midX - width / 2, y: rect.midY - height / 2, width: width, height: height)
        return scaled.moved(by: .zero)
    }

    /// What is kept, in whole pixels.
    public var pixels: CGRect {
        let x = min(rect.minX.rounded(), bounds.width - 1)
        let y = min(rect.minY.rounded(), bounds.height - 1)
        return CGRect(
            x: x,
            y: y,
            width: max(1, min(rect.width.rounded(), bounds.width - x)),
            height: max(1, min(rect.height.rounded(), bounds.height - y))
        )
    }

    /// The largest size of an aspect ratio that fits in the picture.
    private static func fitted(_ bounds: CGSize, aspectRatio: Double?) -> CGSize {
        guard let aspectRatio, aspectRatio > 0 else {
            return bounds
        }
        let width = min(bounds.width, bounds.height * aspectRatio)
        return CGSize(width: width, height: width / aspectRatio)
    }

    /// How large the selection can be along an axis when a side is dragged: to the picture's own
    /// side, or on both sides alike around its middle when neither is.
    private func room(_ side: Double, start: Double, end: Double, limit: Double) -> Double {
        if side < 0 {
            return end
        }
        if side > 0 {
            return limit - start
        }
        return aspectRatio == nil ? end - start : 2 * min((start + end) / 2, limit - (start + end) / 2)
    }

    private func origin(_ side: Double, start: Double, end: Double, size: Double) -> Double {
        if side < 0 {
            return end - size
        }
        return side > 0 ? start : (start + end) / 2 - size / 2
    }
}
