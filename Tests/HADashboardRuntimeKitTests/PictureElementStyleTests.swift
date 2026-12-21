@testable import HADashboardRuntimeKit
import Testing

/// Where an element of a `picture-elements` card goes, from its CSS style.
struct PictureElementStyleTests {
    @Test(arguments: [
        ("50%", PictureElementLength.fraction(0.5)), ("12px", .points(12)), (" 7 ", .points(7)),
        ("-25%", .fraction(-0.25)),
    ])
    func lengthsAreSharesOrPoints(css: String, length: PictureElementLength) {
        #expect(PictureElementLength(css: css) == length)
    }

    @Test func otherLengthsAreNotRead() {
        #expect(PictureElementLength(css: "calc(50% - 4px)") == nil)
        #expect(PictureElementLength(css: "2em") == nil)
        #expect(PictureElementLength(css: nil) == nil)
    }

    @Test func anElementIsCentredOnItsPlaceUnlessItsTransformSaysOtherwise() {
        let centred = PictureElementStyle(["left": "25%", "top": "40px"])
        #expect(centred.left == .fraction(0.25))
        #expect(centred.top == .points(40))
        #expect(centred.anchorX == 0.5 && centred.anchorY == 0.5)
        let corner = PictureElementStyle(["transform": "none"])
        #expect(corner.anchorX == 0 && corner.anchorY == 0)
        let shifted = PictureElementStyle(["transform": "translate(-100%, -25%) scale(2)"])
        #expect(shifted.anchorX == 1 && shifted.anchorY == 0.25)
        let horizontal = PictureElementStyle(["transform": "translate(-50%)"])
        #expect(horizontal.anchorX == 0.5 && horizontal.anchorY == 0)
    }

    @Test func theLooksTheAppDrawsAreRead() {
        let style = PictureElementStyle(["color": "red", "width": "10%", "--mdc-icon-size": "40px"])
        #expect(style.color == "red")
        #expect(style.width == .fraction(0.1))
        #expect(style.iconSize == 40)
    }

    @Test func thePictureIsTheCamerasTheStatesTheImageEntitysThenItsOwn() {
        #expect(PictureElementsImage.source(
            cameraImage: "camera.door", stateImage: nil, entity: nil, imageEntityId: nil, imageEntity: nil,
            image: "/a.png"
        ) == .camera(entityId: "camera.door"))
        #expect(PictureElementsImage.source(
            cameraImage: nil, stateImage: nil, entity: nil, imageEntityId: nil, imageEntity: nil, image: "/a.png"
        ) == .serverPath("/a.png"))
    }
}
