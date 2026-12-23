import CoreGraphics
@testable import HADashboardRuntimeKit
import Testing

/// The part of a picture that is kept when it is cropped, as `image-cropper-dialog` lets it be.
struct RegistriesPictureCropTests {
    private let bounds = CGSize(width: 1000, height: 500)

    @Test func theSidesAreNamedAfterTheirCursors() {
        #expect(RegistriesPictureHandle.allCases.map(\.rawValue).sorted() == [
            "e-resize", "n-resize", "ne-resize", "nw-resize", "s-resize", "se-resize", "sw-resize", "w-resize",
        ])
        #expect(RegistriesPictureHandle.allCases.filter(\.isCorner).count == 4)
    }

    @Test func aPictureIsKeptWholeWhenItHasTheShapeAskedFor() {
        #expect(RegistriesPictureCrop.area.acceptsOriginal(width: 640, height: 480))
        #expect(RegistriesPictureCrop.person.acceptsOriginal(width: 512, height: 512))
        #expect(RegistriesPictureCrop.person.acceptsOriginal(width: 512, height: 511))
        #expect(!RegistriesPictureCrop.person.acceptsOriginal(width: 512, height: 510))
        #expect(!RegistriesPictureCrop.person.acceptsOriginal(width: 0, height: 0))
    }

    @Test func itStartsOnTheMiddleOfThePicture() {
        #expect(RegistriesPictureSelection(bounds: bounds).pixels == CGRect(x: 100, y: 50, width: 800, height: 400))
        #expect(
            RegistriesPictureSelection(bounds: bounds, aspectRatio: 1).pixels
                == CGRect(x: 300, y: 50, width: 400, height: 400)
        )
    }

    @Test func movingItStopsAtThePicturesSides() {
        let selection = RegistriesPictureSelection(bounds: bounds, aspectRatio: 1)
        #expect(selection.moved(by: CGSize(width: 10, height: -20)).pixels.origin == CGPoint(x: 310, y: 30))
        #expect(selection.moved(by: CGSize(width: 5000, height: 5000)).pixels.origin == CGPoint(x: 600, y: 100))
        #expect(selection.moved(by: CGSize(width: -5000, height: -5000)).pixels.origin == .zero)
    }

    @Test func aFreeSelectionTakesAnyShape() {
        let selection = RegistriesPictureSelection(bounds: bounds)
        let bottomRight = selection.resized(.bottomTrailing, by: CGSize(width: 5000, height: -100), minimumSide: 50)
        #expect(bottomRight.pixels == CGRect(x: 100, y: 50, width: 900, height: 300))
        let leading = selection.resized(.leading, by: CGSize(width: 100, height: 400), minimumSide: 50)
        #expect(leading.pixels == CGRect(x: 200, y: 50, width: 700, height: 400))
        let smallest = selection.resized(.topLeading, by: CGSize(width: 5000, height: 5000), minimumSide: 50)
        #expect(smallest.pixels == CGRect(x: 850, y: 400, width: 50, height: 50))
    }

    @Test func aSelectionWithAShapeKeepsIt() {
        let selection = RegistriesPictureSelection(bounds: bounds, aspectRatio: 1)
        for handle in RegistriesPictureHandle.allCases {
            for offset in [-5000.0, -40, 40, 5000] {
                let rect = selection.resized(handle, by: CGSize(width: offset, height: offset / 2), minimumSide: 50).rect
                #expect(abs(rect.width - rect.height) < 0.001, "\(handle) \(offset)")
                #expect(rect.width >= 49.999, "\(handle) \(offset)")
                #expect(CGRect(origin: .zero, size: bounds).insetBy(dx: -0.001, dy: -0.001).contains(rect), "\(handle)")
            }
        }
        // The corner across stays where it is.
        let larger = selection.resized(.bottomTrailing, by: CGSize(width: 20, height: 0), minimumSide: 50)
        #expect(larger.pixels == CGRect(x: 300, y: 50, width: 420, height: 420))
    }

    @Test func itIsScaledAroundItsMiddle() {
        let selection = RegistriesPictureSelection(bounds: bounds, aspectRatio: 1)
        #expect(selection.scaled(by: 0.5, minimumSide: 50).pixels == CGRect(x: 400, y: 150, width: 200, height: 200))
        #expect(selection.scaled(by: 10, minimumSide: 50).pixels == CGRect(x: 250, y: 0, width: 500, height: 500))
        #expect(selection.scaled(by: 0.01, minimumSide: 50) == selection)
    }
}
