import Foundation
@testable import HADashboardKit
@testable import HADashboardRuntimeKit
import HAKit
import Testing

/// The small rules cards share: an attribute in place of a state, how bright an icon is and what a
/// picture glance card's parts do.
struct EntityCardRulesTests {
    @Test func anAttributeIsWrittenBetweenItsPrefixAndSuffix() {
        let entity = Fixtures.entity("light.lamp", "on", ["brightness": 128, "effect": "rainbow", "gone": NSNull()])
        #expect(EntityAttributeText.text("effect", of: entity, prefix: "~", suffix: "!") == "~rainbow!")
        #expect(EntityAttributeText.text("brightness", of: entity) == "128")
        #expect(EntityAttributeText.text("gone", of: entity, prefix: "~") == nil)
        #expect(EntityAttributeText.text("missing", of: entity, prefix: "~") == nil)
        #expect(EntityAttributeText.text("effect", of: nil) == nil)
    }

    @Test(arguments: [(255.0, 1.0), (5, 0.5), (130, 0.75), (0, 1), (400, 1)])
    func aDimmedLightsIconIsDimmed(brightness: Double, factor: Double) {
        let light = Fixtures.entity("light.lamp", "on", ["brightness": brightness])
        #expect(EntityIconBrightness.factor(of: light) == factor)
    }

    @Test func whatHasNoBrightnessOfItsOwnIsNotDimmed() {
        #expect(EntityIconBrightness.factor(of: nil) == 1)
        #expect(EntityIconBrightness.factor(of: Fixtures.entity("light.lamp", "on")) == 1)
        #expect(EntityIconBrightness.factor(of: Fixtures.entity("plant.fern", "ok", ["brightness": 5])) == 1)
    }

    private func glance(_ options: [String: HADashboardValue]) throws -> HADashboardPictureGlanceCard {
        let config = HADashboardValue.object(["entities": ["light.lamp", "sensor.hall"]].merging(options) { $1 })
        return try #require(HADashboardPictureGlanceCard(value: config))
    }

    @Test func aPictureGlanceSwitchesWhatCanBeSwitched() throws {
        let card = try glance([:])
        #expect(card.entities.map(card.switches) == [true, false])
        let dialogs = try glance(["force_dialog": true])
        #expect(dialogs.entities.map(dialogs.switches) == [false, false])
    }

    @Test func thePictureStandsForTheEntityItShows() throws {
        #expect(try glance([:]).pictureEntity == nil)
        #expect(try !glance([:]).pictureActs)
        let image = try glance(["image_entity": "image.door"])
        #expect(image.pictureEntity == "image.door")
        #expect(image.pictureActs)
        let camera = try glance(["image_entity": "image.door", "camera_image": "camera.door"])
        #expect(camera.pictureEntity == "camera.door")
        #expect(try glance(["camera_image": "camera.door", "entity": "light.lamp"]).pictureEntity == "light.lamp")
        #expect(try !glance(["entity": "light.lamp", "tap_action": ["action": "none"]]).pictureActs)
    }
}
