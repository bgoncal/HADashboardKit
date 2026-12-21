@testable import HADashboardRuntimeKit
import HAKit
import Testing

/// Where an image entity's picture is: `computeImageUrl`.
struct ImageEntityPictureTests {
    @Test func theImageProxyWithTheEntitysTokenAndState() throws {
        let image = try #require(Fixtures.entity("image.doorbell", "2026-12-21T08:00:00", ["access_token": "abc"]))
        #expect(
            ImageEntityPicture.path(of: image) == "/api/image_proxy/image.doorbell?token=abc&state=2026-12-21T08:00:00"
        )
    }

    @Test func nothingWithoutAToken() throws {
        let image = try #require(Fixtures.entity("image.doorbell", "unavailable"))
        #expect(ImageEntityPicture.path(of: image) == nil)
    }
}
