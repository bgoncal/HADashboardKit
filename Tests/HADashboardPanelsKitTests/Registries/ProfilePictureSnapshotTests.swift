#if os(iOS)
import Foundation
@testable import HADashboardPanelsKit
import HADashboardUIKit
import SwiftUI
import Testing

/// Draws the editor of the user's own profile and the cropping of a picture, in light and dark.
@Suite(.serialized)
@MainActor
struct ProfilePictureSnapshotTests {
    init() {
        RegistriesSnapshot.prepare()
    }

    @Test func editProfile() async {
        await assertEditor(person: ["user_id": "preview-user", "editable": true], named: "edit-profile")
    }

    @Test func editProfileOfAPersonConfiguredInYAML() async {
        await assertEditor(person: ["user_id": "preview-user", "editable": false], named: "edit-profile-yaml")
    }

    @Test func editProfileWithoutAPerson() async {
        await assertEditor(person: [:], named: "edit-profile-unlinked")
    }

    @Test func cropAPersonsPicture() async {
        await assertCrop(.person, named: "crop-person")
    }

    @Test func cropAnAreasPicture() async {
        await assertCrop(.area, named: "crop-area")
    }

    private func assertEditor(person attributes: [String: HADashboardValue], named name: String) async {
        var hass = DashboardConfigPreviewFixtures.context.hass
        hass.states["person.bruno"] = DashboardEntityState(
            entityId: "person.bruno",
            state: "home",
            attributes: attributes
        )
        let host = DashboardRegistriesPreviewHost(context: DashboardContext(
            hass: hass,
            describer: DashboardPreviewFixtures.describer
        ))
        await RegistriesSnapshot.assert(
            DashboardEditProfileSheet(
                host: host,
                user: ProfileUser(id: "preview-user", name: "Alex Johnson"),
                onSave: {}
            ),
            suite: "ProfilePictureSnapshotTests",
            named: name
        )
    }

    private func assertCrop(_ crop: RegistriesPictureCrop, named name: String) async {
        let data = RegistriesPreviewFixtures.picture.pngData() ?? Data()
        await RegistriesSnapshot.assert(
            RegistriesPictureCropSheet(
                picture: RegistriesPickedPicture(data: data, type: .png),
                crop: crop,
                onDone: { _, _ in }
            ),
            suite: "ProfilePictureSnapshotTests",
            named: name
        )
    }
}
#endif
