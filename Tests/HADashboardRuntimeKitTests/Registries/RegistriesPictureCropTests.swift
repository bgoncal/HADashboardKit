@testable import HADashboardRuntimeKit
import Testing

/// How a picture is cropped before it is uploaded, as `image-cropper-dialog` is asked for it.
struct RegistriesPictureCropTests {
    @Test func aPictureIsKeptWholeWhenItHasTheShapeAskedFor() {
        #expect(RegistriesPictureCrop.area.acceptsOriginal(width: 640, height: 480))
        #expect(RegistriesPictureCrop.person.acceptsOriginal(width: 512, height: 512))
        #expect(RegistriesPictureCrop.person.acceptsOriginal(width: 512, height: 511))
        #expect(!RegistriesPictureCrop.person.acceptsOriginal(width: 512, height: 510))
        #expect(!RegistriesPictureCrop.person.acceptsOriginal(width: 0, height: 0))
    }
}
