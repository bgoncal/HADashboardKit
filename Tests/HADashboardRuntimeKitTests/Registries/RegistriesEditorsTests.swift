import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// The registries' editors ask what the frontend's dialogs ask, in their order, and send what
/// they send.
struct RegistriesEditorsTests {
    private let strings = RegistriesStrings()

    /// The names of a schema's fields, a section's among them.
    private func names(_ fields: [HADashboardFormField]) -> [String] {
        fields.flatMap { $0.children.isEmpty ? [$0.name] : names($0.children) }
    }

    // MARK: Labels (`dialog-label-detail`)

    @Test func theLabelEditorAsksNameIconColourAndDescription() {
        let fields = RegistriesLabelEditor.fields
        #expect(fields.map(\.name) == ["name", "icon", "color", "description"])
        #expect(fields.map(\.isRequired) == [true, false, false, false])
        guard case let .selector(.select(colors)) = fields[2].kind else {
            Issue.record("The colour is not a list")
            return
        }
        #expect(colors.options.map(\.value) == RegistriesThemeColor.palette.map(\.rawValue))
        #expect(colors.options.first?.label == "Primary")
        #expect(colors.allowsCustomValue)
        #expect(Set(RegistriesLabelEditor.labels(strings).keys) == Set(fields.map(\.name)))
    }

    @Test func aLabelIsSentTrimmedWithNullForWhatIsEmpty() {
        let data: [String: HADashboardValue] = ["name": " Lighting ", "icon": "", "color": "red", "description": "  "]
        #expect(RegistriesLabelEditor.request(data, labelId: nil) == .createLabel(values: [
            "name": "Lighting", "icon": .null, "color": "red", "description": .null,
        ]))
        #expect(RegistriesLabelEditor.request(data, labelId: "lighting") == .updateLabel(labelId: "lighting", changes: [
            "name": "Lighting", "icon": .null, "color": "red", "description": .null,
        ]))
    }

    @Test func aLabelsEditorStartsWithItsValues() {
        let label = ConfigLabel(labelId: "l", name: "Lighting", icon: "mdi:lamp", color: "amber", description: "Lamps")
        #expect(RegistriesLabelEditor.data(of: label) == [
            "name": "Lighting", "icon": "mdi:lamp", "color": "amber", "description": "Lamps",
        ])
        #expect(RegistriesLabelEditor.data(of: nil).isEmpty)
    }

    // MARK: Areas (`dialog-area-registry-detail`)

    @Test func theAreaEditorAsksWhatTheDialogAsks() {
        let fields = RegistriesAreaEditor.fields()
        #expect(names(fields) == [
            "name", "icon", "floor_id", "labels", "aliases", "temperature_entity_id", "humidity_entity_id",
            "occupancy_entity_id",
        ])
        #expect(RegistriesAreaEditor.pictureFollows == "labels")
        #expect(fields.first?.isRequired == true)
        #expect(fields.filter { !$0.children.isEmpty }.map(\.isFlattened) == [true, true])
        guard case let .selector(.entity(occupancy)) = fields[5].children[2].kind else {
            Issue.record("The occupancy sensor is not an entity")
            return
        }
        #expect(occupancy.filters == [
            HADashboardEntitySelectorFilter(domains: ["binary_sensor"], deviceClasses: ["motion", "occupancy"]),
        ])
    }

    @Test func aNewAreaLeavesOutWhatIsEmptyAndAnExistingOneSendsNull() {
        let data: [String: HADashboardValue] = ["name": " Kitchen ", "labels": ["cozy"], "aliases": ["Cuisine", " "]]
        #expect(RegistriesAreaEditor.request(data, areaId: nil) == .createArea(values: [
            "name": "Kitchen", "labels": ["cozy"], "aliases": ["Cuisine"], "temperature_entity_id": .null,
            "humidity_entity_id": .null,
        ]))
        #expect(RegistriesAreaEditor.request(data, areaId: "kitchen") == .updateArea(areaId: "kitchen", changes: [
            "name": "Kitchen", "labels": ["cozy"], "aliases": ["Cuisine"], "picture": .null, "icon": .null,
            "floor_id": .null, "temperature_entity_id": .null, "humidity_entity_id": .null,
        ]))
    }

    /// Home Assistant 2026.12 has no occupancy sensor on an area and refuses the key.
    @Test func theOccupancySensorIsSentOnlyWhenSetOrTakenAway() {
        let none: [String: HADashboardValue] = ["name": "Kitchen"]
        #expect(RegistriesAreaEditor.values(none, isNew: true)["occupancy_entity_id"] == nil)
        #expect(RegistriesAreaEditor.values(none, isNew: false)["occupancy_entity_id"] == nil)
        #expect(RegistriesAreaEditor.values(none, isNew: false, original: none)["occupancy_entity_id"] == nil)

        let picked: [String: HADashboardValue] = ["name": "Kitchen", "occupancy_entity_id": "binary_sensor.motion"]
        #expect(RegistriesAreaEditor.values(picked, isNew: true)["occupancy_entity_id"] == "binary_sensor.motion")
        #expect(RegistriesAreaEditor.values(picked, isNew: false, original: none)["occupancy_entity_id"]
            == "binary_sensor.motion")
        // Taken away from an area that had one: cleared with `null`.
        #expect(RegistriesAreaEditor.values(none, isNew: false, original: picked)["occupancy_entity_id"] == .null)
        guard case let .updateArea(_, changes) = RegistriesAreaEditor.request(none, areaId: "kitchen", original: picked)
        else {
            Issue.record("An area that exists was not updated")
            return
        }
        #expect(changes["occupancy_entity_id"] == .null)
        // The sensors every supported server knows are always sent.
        #expect(RegistriesAreaEditor.values(none, isNew: true)["temperature_entity_id"] == .null)
        #expect(RegistriesAreaEditor.values(none, isNew: true)["humidity_entity_id"] == .null)
    }

    @Test func anAreasEditorStartsWithItsEntryWithoutItsNulls() {
        let entry: HADashboardValue = [
            "area_id": "kitchen", "name": "Kitchen", "icon": .null, "floor_id": "ground", "labels": ["cozy"],
            "aliases": [], "picture": .null, "temperature_entity_id": "sensor.t", "humidity_entity_id": .null,
            "occupancy_entity_id": .null, "created_at": 0,
        ]
        #expect(RegistriesAreaEditor.data(of: entry) == [
            "name": "Kitchen", "floor_id": "ground", "labels": ["cozy"], "aliases": [],
            "temperature_entity_id": "sensor.t",
        ])
        #expect(RegistriesAreaEditor.data(of: nil, suggestedName: "Attic") == ["name": "Attic"])
    }

    // MARK: Floors (`dialog-floor-registry-detail`)

    @Test func theFloorEditorAsksNameLevelIconAreasAndAliases() {
        #expect(names(RegistriesFloorEditor.fields()) == ["name", "level", "icon", "areas", "aliases"])
    }

    @Test func aFloorIsSentWithItsLevelAndAliases() {
        let data: [String: HADashboardValue] = ["name": "Ground ", "level": 0, "aliases": ["Downstairs"]]
        #expect(RegistriesFloorEditor.request(data, floorId: nil) == .createFloor(values: [
            "name": "Ground", "level": 0, "aliases": ["Downstairs"],
        ]))
        #expect(RegistriesFloorEditor.request(["name": "Ground"], floorId: "ground") == .updateFloor(
            floorId: "ground",
            changes: ["name": "Ground", "level": .null, "aliases": [], "icon": .null]
        ))
    }

    @Test func savingAFloorMovesTheAreasPickedAndTakenOut() {
        let requests = RegistriesFloorEditor.areaRequests(
            ["areas": ["kitchen", "attic"]],
            floorId: "ground",
            areasBefore: ["kitchen", "living_room"]
        )
        #expect(requests == [
            .updateArea(areaId: "attic", changes: ["floor_id": "ground"]),
            .updateArea(areaId: "living_room", changes: ["floor_id": .null]),
        ])
        #expect(RegistriesFloorEditor.data(of: ["name": "Ground", "level": 0, "icon": .null], areaIds: ["a"]) == [
            "name": "Ground", "level": 0, "areas": ["a"],
        ])
    }

    // MARK: Categories (`dialog-category-registry-detail`)

    @Test func aCategoryIsSentInItsScope() {
        #expect(RegistriesCategoryEditor.fields.map(\.name) == ["name", "icon"])
        #expect(RegistriesCategoryEditor.request(["name": " Lights "], scope: .automation, categoryId: nil)
            == .createCategory(scope: .automation, values: ["name": "Lights"]))
        #expect(RegistriesCategoryEditor.request(["name": "Lights"], scope: .scene, categoryId: "c")
            == .updateCategory(scope: .scene, categoryId: "c", changes: ["name": "Lights", "icon": .null]))
        #expect(RegistriesCategoryEditor.data(of: ConfigCategory(categoryId: "c", name: "Lights", icon: "mdi:lamp"))
            == ["name": "Lights", "icon": "mdi:lamp"])
    }

    // MARK: Tags (`dialog-tag-detail`)

    @Test func aNewTagTakesACustomIdOnlyWhenAskedFor() {
        #expect(RegistriesTagEditor.fields(isNew: true).map(\.name) == ["name", "use_custom_id", "tag_id"])
        #expect(RegistriesTagEditor.fields(isNew: false).map(\.name) == ["name"])
        #expect(RegistriesTagEditor.request(["name": "Door", "use_custom_id": true, "tag_id": " abc "], tagId: nil)
            == .createTag(tagId: "abc", values: ["name": "Door"]))
        #expect(RegistriesTagEditor.request(["name": "Front door"], tagId: "abc")
            == .updateTag(tagId: "abc", changes: ["name": "Front door"]))
        #expect(RegistriesTagEditor.qrCodeData(tagId: "abc") == "https://www.home-assistant.io/tag/abc")
    }

    /// The server refuses `tag/create` without a `tag_id`.
    @Test func aNewTagWithoutAnIdOfItsOwnIsGivenOne() {
        #expect(RegistriesTagEditor.request(["name": " Door ", "tag_id": "abc"], tagId: nil, generatedId: "made")
            == .createTag(tagId: "made", values: ["name": "Door"]))
        #expect(RegistriesTagEditor.request(["name": "Door", "use_custom_id": true, "tag_id": ""], tagId: nil, generatedId: "made")
            .data == ["tag_id": "made", "name": "Door"])
        guard case let .createTag(tagId?, _) = RegistriesTagEditor.request(["name": "Door"], tagId: nil) else {
            Issue.record("A new tag was sent without an id")
            return
        }
        #expect(UUID(uuidString: tagId) != nil)
        #expect(tagId == tagId.lowercased())
        #expect(RegistriesTagEditor.request(["name": "Door"], tagId: nil).data["tag_id"]?.stringValue?.isEmpty == false)
    }

    @Test func theCustomIdFieldShowsOnceACustomIdIsAskedFor() {
        let field = RegistriesTagEditor.fields(isNew: true)[2]
        #expect(!HADashboardFormVisibility.isVisible(field.visible, data: [:]))
        #expect(!HADashboardFormVisibility.isVisible(field.visible, data: ["use_custom_id": false]))
        #expect(HADashboardFormVisibility.isVisible(field.visible, data: ["use_custom_id": true]))
    }

    // MARK: People (`dialog-person-detail`)

    @Test func aPersonIsSentWithAllFourValues() {
        #expect(RegistriesPersonEditor.fields.map(\.name) == ["name", "device_trackers"])
        #expect(RegistriesPersonEditor.pictureFollows == "name")
        let data: [String: HADashboardValue] = ["name": " Anne ", "device_trackers": ["device_tracker.phone"]]
        #expect(RegistriesPersonEditor.request(data, person: nil) == .createPerson(values: [
            "name": "Anne", "device_trackers": ["device_tracker.phone"], "user_id": .null, "picture": .null,
        ]))
        let person = ConfigPerson(id: "anne", name: "Anne", userId: "user1", picture: "/api/image/serve/1/512x512")
        #expect(RegistriesPersonEditor.data(of: person) == [
            "name": "Anne", "picture": "/api/image/serve/1/512x512", "device_trackers": [],
        ])
        #expect(RegistriesPersonEditor.request(RegistriesPersonEditor.data(of: person), person: person)
            == .updatePerson(personId: "anne", changes: [
                "name": "Anne", "device_trackers": [], "user_id": "user1", "picture": "/api/image/serve/1/512x512",
            ]))
    }

    // MARK: Pictures (`ha-picture-upload`)

    @Test func aPictureIsUploadedAsAJPEGAPNGOrAGIFAndKeptByItsAddress() {
        #expect(RegistriesPictureType.allCases.map(\.rawValue) == ["image/png", "image/jpeg", "image/gif", "unknown"])
        #expect(RegistriesPictureType(mimeType: "IMAGE/PNG") == .png)
        #expect(RegistriesPictureType(mimeType: "image/heic") == .unknown)
        #expect(RegistriesPictureType(mimeType: nil) == .unknown)
        let data = Data([1, 2, 3])
        #expect(RegistriesPicture.upload(data, type: .jpeg)
            == .uploadImage(data: data, fileName: "picture.jpg", contentType: "image/jpeg"))
        #expect(RegistriesPicture.upload(data, type: .gif)
            == .uploadImage(data: data, fileName: "picture.gif", contentType: "image/gif"))
        #expect(RegistriesPicture.upload(data, type: .unknown) == nil)
        #expect(RegistriesPicture.address(uploaded: ["id": "abc123", "name": "picture.jpg"])
            == "/api/image/serve/abc123/512x512")
        #expect(RegistriesPicture.address(uploaded: .null) == nil)
    }

    // MARK: Zones (`dialog-zone-detail`, `dialog-home-zone-detail`)

    @Test func theZoneEditorAsksNameIconLocationAndPassive() {
        #expect(RegistriesZoneEditor.fields.map(\.name) == ["name", "icon", "latitude", "longitude", "radius", "passive"])
        #expect(RegistriesZoneEditor.fields.map(\.isRequired) == [true, false, true, true, true, false])
        #expect(RegistriesZoneEditor.locationFields.map(\.name) == ["latitude", "longitude", "radius"])
    }

    @Test func aNewZoneStartsAtHomeAHundredMetresWide() {
        #expect(RegistriesZoneEditor.data(of: nil, home: (52.3, 4.9)) == [
            "name": "", "latitude": 52.3, "longitude": 4.9, "radius": 100, "passive": false,
        ])
        let zone = ConfigZone(id: "office", name: "Office", icon: "mdi:briefcase", latitude: 1, longitude: 2, radius: 50)
        #expect(RegistriesZoneEditor.data(of: zone, home: (0, 0)) == [
            "name": "Office", "icon": "mdi:briefcase", "latitude": 1, "longitude": 2, "radius": 50, "passive": false,
        ])
    }

    /// "Create zone" from a person's details: the new zone starts where the person is.
    @Test func aNewZoneStartsAtThePlaceItWasAskedFor() {
        let data = RegistriesZoneEditor.data(of: nil, home: (48.85, 2.35))
        #expect(data["latitude"] == 48.85)
        #expect(data["longitude"] == 2.35)
        #expect(data["radius"] == 100)
    }

    @Test func aZoneIsSentWithoutAnEmptyIcon() {
        let data: [String: HADashboardValue] = [
            "name": "Office", "icon": "", "latitude": 1, "longitude": 2, "radius": 50, "passive": true,
        ]
        #expect(RegistriesZoneEditor.request(data, zoneId: nil) == .createZone(values: [
            "name": "Office", "latitude": 1, "longitude": 2, "radius": 50, "passive": true,
        ]))
        var withIcon = data
        withIcon["icon"] = "mdi:briefcase"
        #expect(RegistriesZoneEditor.request(withIcon, zoneId: "office") == .updateZone(zoneId: "office", changes: [
            "name": "Office", "icon": "mdi:briefcase", "latitude": 1, "longitude": 2, "radius": 50, "passive": true,
        ]))
    }

    @Test func anIconWithoutAPrefixIsRefused() {
        #expect(RegistriesZoneEditor.problem(["icon": "home"], strings: strings) == strings.zoneIconError)
        #expect(RegistriesZoneEditor.problem(["icon": "mdi:home"], strings: strings) == nil)
        #expect(RegistriesZoneEditor.problem([:], strings: strings) == nil)
    }

    @Test func theHomeZoneIsMovedThroughTheCoreConfiguration() {
        #expect(RegistriesZoneEditor.homeRequest(["latitude": 52.3, "longitude": 4.9, "radius": 250])
            == .updateHomeZone(latitude: 52.3, longitude: 4.9, radius: 250))
        #expect(RegistriesZoneEditor.homeRequest(["latitude": 52.3, "longitude": 4.9])
            == .updateHomeZone(latitude: 52.3, longitude: 4.9, radius: 100))
    }

    // MARK: Users (`dialog-add-user`, `dialog-user-detail`)

    @Test func addingAUserAsksNameUsernamePasswordTwiceAndTheTwoSwitches() {
        #expect(RegistriesUserEditor.addFields.map(\.name) == [
            "name", "username", "password", "password_confirm", "local_only", "admin",
        ])
        #expect(RegistriesUserEditor.addFields.map(\.isRequired) == [true, true, true, true, false, false])
    }

    @Test func aUserIsMadeThenGivenTheirCredentials() {
        let data: [String: HADashboardValue] = [
            "name": "Anne", "username": "anne", "password": "secret", "password_confirm": "secret", "admin": true,
        ]
        #expect(RegistriesUserEditor.createRequest(data)
            == .createUser(name: "Anne", groupIds: ["system-admin"], isLocalOnly: false))
        #expect(RegistriesUserEditor.createRequest(["name": "Bob", "local_only": true])
            == .createUser(name: "Bob", groupIds: ["system-users"], isLocalOnly: true))
        #expect(RegistriesUserEditor.credentialsRequest(data, userId: "u1")
            == .createCredentials(userId: "u1", username: "anne", password: "secret"))
        #expect(RegistriesUserEditor.createdUserId(["user": ["id": "u1", "name": "Anne"]]) == "u1")
        #expect(RegistriesUserEditor.passwordProblem(data, strings: strings) == nil)
        #expect(RegistriesUserEditor.passwordProblem(["password": "a", "password_confirm": "b"], strings: strings)
            == "Passwords don't match")
    }

    @Test func aUsersDetailsAreSentWhole() {
        let user = ConfigUser(id: "u1", name: "Anne", username: "anne", isLocalOnly: true, groups: [.admin])
        #expect(RegistriesUserEditor.data(of: user) == [
            "name": "Anne", "is_active": true, "local_only": true, "admin": true,
        ])
        var data = RegistriesUserEditor.data(of: user)
        data["admin"] = false
        #expect(RegistriesUserEditor.updateRequest(data, userId: "u1") == .updateUser(userId: "u1", changes: [
            "name": "Anne", "is_active": true, "group_ids": ["system-users"], "local_only": true,
        ]))
    }

    @Test func theOwnerAndSystemUsersAreProtected() {
        let owner = ConfigUser(id: "o", name: "Owner", username: "owner", isOwner: true, groups: [.admin])
        let system = ConfigUser(id: "s", name: "Supervisor", isSystemGenerated: true)
        let user = ConfigUser(id: "u", name: "Anne", username: "anne", isActive: false, isLocalOnly: true)
        #expect(RegistriesUserEditor.detailFields(of: owner).map(\.isDisabled) == [false, true, false, true])
        #expect(RegistriesUserEditor.detailFields(of: system).map(\.name) == ["is_active", "local_only", "admin"])
        #expect(RegistriesUserEditor.detailFields(of: system).allSatisfy { $0.isDisabled })
        #expect(RegistriesUserEditor.detailFields(of: user).allSatisfy { !$0.isDisabled })
        #expect(!RegistriesUserEditor.canDelete(owner))
        #expect(!RegistriesUserEditor.canDelete(system))
        #expect(RegistriesUserEditor.canDelete(user))
        #expect(RegistriesUserEditor.canChangeCredentials(of: user, viewerIsOwner: true))
        #expect(!RegistriesUserEditor.canChangeCredentials(of: user, viewerIsOwner: false))
        #expect(!RegistriesUserEditor.canChangeCredentials(of: system, viewerIsOwner: true))
        #expect(RegistriesUserEditor.badges(of: owner, strings: strings) == ["Owner"])
        #expect(RegistriesUserEditor.badges(of: system, strings: strings) == ["System user"])
        #expect(RegistriesUserEditor.badges(of: user, strings: strings) == ["Local user", "Disabled"])
    }

    // MARK: What is typed as it is

    /// What the server compares letter by letter is marked for the keyboard to leave alone.
    @Test func usernamesAndIdsAreMarkedToBeKeptAsTyped() {
        func autocomplete(_ field: HADashboardFormField?) -> String? {
            guard case let .selector(.text(text))? = field?.kind else {
                return nil
            }
            return text.autocomplete
        }
        #expect(autocomplete(RegistriesUserEditor.addFields.first { $0.name == "username" }) == "username")
        #expect(autocomplete(RegistriesTagEditor.fields(isNew: true).first { $0.name == "tag_id" }) == "off")
        #expect(autocomplete(RegistriesUserEditor.addFields.first { $0.name == "name" }) == nil)
    }

    // MARK: Words

    @Test func theWordsAreTheFrontends() {
        #expect(strings.editItem("Kitchen") == "Edit Kitchen")
        #expect(strings.areaDeleteTitle("Kitchen") == "Delete Kitchen?")
        #expect(strings.labelDeleteText("Lighting")
            == "Are you sure you want to delete label Lighting? It will be removed from all areas, devices, and entities.")
        #expect(strings.tagDeleteText("Door") == "The tag 'Door' will be permanently deleted.")
        #expect(strings.personDeleteTitle("Anne") == "Delete Anne?")
        #expect(strings.userDeleteTitle("Anne") == "Delete Anne?")
        #expect(strings.userGroup(.admin) == "Administrators")
        #expect(strings.userGroup(.users) == "Users")
        #expect(strings.categoryScope(.helpers) == "Helpers")
        #expect(strings.colorName(.deepPurple) == "Deep purple")
    }
}
