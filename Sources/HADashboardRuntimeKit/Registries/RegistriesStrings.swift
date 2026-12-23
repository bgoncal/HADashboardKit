import Foundation

/// The words of the registry editors and of the device, entity, helper and integration dialogs.
/// English by default, as the frontend writes them (`src/translations/en.json`); the host sets its
/// translations in `\.registriesStrings`. Plurals and words with a name in them are functions.
/// Held by reference, as the pages' other words are: a view that reads them from the environment
/// then carries a pointer rather than every word, which on a phone's main thread is the difference
/// between a form that opens and a stack that overflows.
public final class RegistriesStrings: @unchecked Sendable {
    public var helpers = RegistriesHelperStrings()
    public var devices = RegistriesDeviceStrings()
    public var entries = RegistriesEntryStrings()
    public var entities = RegistriesEntityStrings()

    // MARK: Common (`ui.common.*`)

    public var cancel = "Cancel"
    public var save = "Save"
    public var create = "Create"
    public var update = "Update"
    public var delete = "Delete"
    public var add = "Add"
    public var remove = "Remove"
    public var edit = "Edit"
    public var close = "Close"
    public var ok = "OK"
    public var unknownError = "Unknown error"
    /// `ui.common.edit_item`.
    public var editItem: @Sendable (_ name: String) -> String = { "Edit \($0)" }
    /// What a page says when the server could not be asked.
    public var loadFailed = "Unable to load. Check your connection to Home Assistant."
    /// `ui.panel.config.zone.detail.required_error_msg`.
    public var required = "This field is required"
    /// `ui.components.label-picker.labels`.
    public var labels = "Labels"
    /// `ui.dialogs.aliases.add`.
    public var addAlias = "Add alias"
    /// `ui.components.color-picker.colors.*`, by the colour's name.
    public var colorName: @Sendable (_ color: RegistriesThemeColor) -> String = { $0.englishName }

    // MARK: Pictures (`ui.components.picture-upload.*`)

    public var pictureAdd = "Add picture"
    public var pictureClear = "Clear picture"
    public var pictureCurrent = "Current picture"
    public var pictureFormats = "Supports JPEG, PNG, or GIF image."
    public var pictureUnsupported = "Unsupported format, please choose a JPEG, PNG, or GIF image."
    /// `ui.common.upload_image_too_large`.
    public var pictureTooLarge: @Sendable (_ name: String) -> String = { "Uploaded image \($0) is too large" }
    /// `ui.dialogs.image_cropper.crop_image`.
    public var pictureCropTitle = "Picture to crop"
    /// `ui.dialogs.image_cropper.crop`.
    public var pictureCrop = "Crop"
    /// `ui.dialogs.image_cropper.use_original`.
    public var pictureUseOriginal = "Use original"
    /// `ui.dialogs.image_cropper.load_error`.
    public var pictureLoadError = "This picture could not be loaded. Try another file."

    // MARK: Areas (`ui.panel.config.areas.*`)

    public var areasTitle = "Areas"
    /// `areas.picker.add_dialog.title`.
    public var addToHome = "Add to your home"
    /// `areas.picker.add_dialog.floor`.
    public var floor = "Floor"
    /// `areas.picker.add_dialog.floor_description`.
    public var floorDescription = "A group of areas, like the ground floor."
    /// `areas.picker.add_dialog.area`.
    public var area = "Area"
    /// `areas.picker.add_dialog.area_description`.
    public var areaDescription = "A room or space, like the kitchen."
    public var areasNone = "Looks like you have no areas yet!"
    public var areasOther = "Other areas"
    public var areaCreate = "Create area"
    public var areaUpdate = "Update area"
    public var areaEdit = "Edit area"
    public var areaAddPicture = "Add a picture"
    public var areaSettings = "Area settings"
    public var areaId = "Area ID"
    public var areaName = "Name"
    public var areaIcon = "Icon"
    public var areaFloor = "Floor"
    public var areaAddLabels = "Add labels"
    public var areaNameRequired = "Name is required"
    public var areaPicture = "Picture"
    /// `areas.add_picture`: what the picture's address is for.
    public var areaPictureHelper = "The address of a picture, as the server serves it or on the web."
    public var areaAliases = "Aliases"
    public var areaAliasesDescription =
        "Aliases are alternative names used in voice assistants to refer to this area."
    public var areaRelatedSensors = "Related sensors"
    public var areaTemperature = "Temperature sensor"
    public var areaTemperatureDescription = "Sensor that represents the area temperature."
    public var areaHumidity = "Humidity sensor"
    public var areaHumidityDescription = "Sensor that represents the area humidity."
    public var areaOccupancy = "Occupancy sensor"
    public var areaOccupancyDescription = "PIR or mmWave sensor that shows whether the area is in use."
    /// `areas.delete.confirmation_title`.
    public var areaDeleteTitle: @Sendable (_ name: String) -> String = { "Delete \($0)?" }
    public var areaDeleteText =
        "This area will be permanently deleted and all devices belonging to this area will become unassigned."
    public var areaNotFound = "Area not found"
    /// `areas.picker.reorder`.
    public var reorder = "Reorder"
    /// `areas.dialog.reorder_floors_areas_title`.
    public var reorderTitle = "Reorder floors and areas"
    /// `areas.dialog.reorder_failed`.
    public var reorderFailed = "Failed to save order"
    /// `areas.dialog.empty_floor`.
    public var reorderEmptyFloor = "No areas on this floor"

    // MARK: Floors (`ui.panel.config.floors.*`, `areas.picker.floor.*`)

    public var floorCreate = "Create floor"
    public var floorUpdate = "Update floor"
    public var floorEdit = "Edit floor"
    public var floorDelete = "Delete floor"
    public var floorId = "Floor ID"
    public var floorName = "Name"
    public var floorLevel = "Level"
    public var floorLevelHelper = "Used to determine the default floor icon. Does not influence the floor order."
    public var floorNameRequired = "Name is required"
    public var floorAreas = "Areas"
    public var floorAreasDescription = "Specify the areas that are on this floor."
    public var floorAddArea = "Add area"
    public var floorAliases = "Aliases"
    public var floorAliasesDescription =
        "Aliases are alternative names used in voice assistants to refer to this floor."
    public var floorDeleteTitle = "Delete floor?"
    public var floorDeleteText = "Deleting the floor will unassign all areas from it."

    // MARK: Labels (`ui.panel.config.labels.*`, `ui.dialogs.label-detail.*`)

    public var labelsTitle = "Labels"
    public var labelsNone = "You don't have any labels"
    public var labelCreate = "Create label"
    public var labelNew = "New label"
    public var labelName = "Name"
    public var labelIcon = "Icon"
    public var labelColor = "Color"
    public var labelDescription = "Description"
    public var labelDeleteTitle = "Delete label?"
    public var labelDeleteText: @Sendable (_ label: String) -> String = {
        "Are you sure you want to delete label \($0)? It will be removed from all areas, devices, and entities."
    }

    // MARK: Categories (`ui.panel.config.category.*`)

    public var categoriesTitle = "Categories"
    public var categoriesNone = "No categories"
    public var categoryEdit = "Edit category"
    public var categoryDelete = "Delete category"
    public var categoryAdd = "Add category"
    public var categoryCreate = "Create category"
    public var categoryName = "Name"
    public var categoryIcon = "Icon"
    public var categoryUnknownError = "An unknown error happened when saving the category"
    public var categoryDeleteTitle = "Delete category?"
    public var categoryDeleteText =
        "This will delete the category and unassign everything that is currently assigned to it."
    /// What each scope's categories are for, by scope.
    public var categoryScope: @Sendable (_ scope: ConfigCategoryScope) -> String = { scope in
        switch scope {
        case .automation: "Automations"
        case .scene: "Scenes"
        case .script: "Scripts"
        case .helpers: "Helpers"
        }
    }

    // MARK: Tags (`ui.panel.config.tag.*`)

    public var tagsTitle = "Tags"
    public var tagsNone = "No tags"
    public var tagAdd = "Add tag"
    public var tagNeverScanned = "Never scanned"
    public var tagNew = "New tag"
    public var tagDetails = "Tag details"
    public var tagName = "Name"
    public var tagDescription = "Description"
    public var tagId = "Tag ID"
    public var tagIdPlaceholder = "Auto-generated if left empty"
    public var tagUseCustomId = "Use a custom tag ID"
    public var tagCustomIdWarning =
        "Tag IDs are written to the physical tag and can't be changed later. A random UUID is usually safer "
            + "because the ID stays decoupled from what the tag does. You can rename the tag any time, and reuse "
            + "the same physical tag in different automations."
    /// `tag.detail.usage`, with the link's words in place.
    public var tagUsage =
        "A tag can trigger an automation when scanned, you can use NFC tags, QR codes or any other kind of tag. "
            + "Use our Companion apps to write this tag to a programmable NFC tag or copy and print the QR code below."
    public var tagDeleteTitle = "Delete tag?"
    public var tagDeleteText: @Sendable (_ tag: String) -> String = { "The tag '\($0)' will be permanently deleted." }
    /// `tag.qr_code_image`.
    public var tagQRCode: @Sendable (_ name: String) -> String = { "QR code for tag \($0)" }

    // MARK: People (`ui.panel.config.person.*`)

    public var peopleTitle = "People"
    public var peopleNone = "Looks like you have not added any people yet."
    public var peopleYAMLNote = "People configured via configuration.yaml cannot be edited via the UI."
    public var personAdd = "Add person"
    public var personName = "Name"
    public var personNameRequired = "Name is required"
    public var personPicture = "Picture"
    public var personLinkedUser = "Linked user"
    public var personNoUser = "None"
    public var personDeviceTrackersIntro = "Select the devices that belong to this person"
    public var personNoDeviceTrackers =
        "When you have devices that indicate the presence of a person, you will be able to assign them to a "
            + "person here. You can add your first device by adding a presence detection integration from the "
            + "integrations page."
    public var personTrackDevice = "Track device"
    public var personPickDevice = "Pick device to track"
    public var personAllowLogin = "Allow login"
    public var personAllowLoginDescription = "Allow access using username and password."
    public var personDeleteTitle: @Sendable (_ name: String) -> String = { "Delete \($0)?" }
    public var personDeleteText =
        "This person will be permanently deleted and all devices belonging to this person will become unassigned."
    public var personDeleteUserTitle = "Delete user account"
    public var personDeleteUserText: @Sendable (_ name: String) -> String = {
        "The user account for '\($0)' will be permanently deleted. You can still track the user, but the person "
            + "will no longer be able to log in."
    }

    // MARK: Zones (`ui.panel.config.zone.*`)

    public var zonesTitle = "Zones"
    public var zonesNone = "Looks like you have not created any zones yet."
    public var zonesYAMLNote = "Zones configured via configuration.yaml cannot be edited via the UI."
    public var zoneCreate = "Create zone"
    public var zoneNew = "New zone"
    public var zoneName = "Name"
    public var zoneIcon = "Icon"
    public var zoneIconError = "Icon should be in the format 'prefix:iconname', for example: 'mdi:home'"
    public var zoneLocation = "Map location"
    public var zoneRadius = "Radius"
    public var zoneLatitude = "Latitude"
    public var zoneLongitude = "Longitude"
    public var zonePassive = "Passive"
    public var zonePassiveNote =
        "Passive zones are hidden in the frontend and not shown as a location of people or device trackers. "
            + "This is useful if you just want to use them for automations."
    public var zoneDeleteText = "Are you sure you want to delete this zone?"
    public var zoneCannotEdit = "Unable to edit zone"
    /// `zone.core_location_dialog`.
    public var zoneHomeLocation = "Home Assistant location"
    /// The unit a radius is written in.
    public var metres = "m"

    // MARK: Users (`ui.panel.config.users.*`)

    public var usersTitle = "Users"
    public var userAdd = "Add user"
    public var userView = "View user"
    public var userDisplayName = "Display name"
    public var userUsername = "Username"
    public var userPassword = "Password"
    public var userPasswordConfirm = "Confirm password"
    public var userPasswordsDoNotMatch = "Passwords don't match"
    public var userLocalOnly = "Local access only"
    public var userLocalOnlyDescription = "Can only log in from the local network"
    public var userAdmin = "Administrator"
    public var userAdminDescription = "Administrators can manage users, devices, automations and dashboards."
    public var userActive = "Active"
    public var userActiveDescription = "Controls if user can log in"
    public var userId = "ID"
    public var userOwner = "Owner"
    public var userSystem = "System user"
    public var userSystemReadOnly = "System users cannot be updated."
    public var userLocal = "Local user"
    public var userNotActive = "Disabled"
    public var userUnnamed = "Unnamed user"
    public var userChangePassword = "Change password"
    public var userChangeUsername = "Change username"
    public var userNewPassword = "New password"
    public var userNewUsername = "New username"
    public var userChange = "Change"
    public var userPasswordChanged = "The password has been changed successfully."
    public var userUsernameChanged = "The username has been changed successfully."
    public var userChangeUsernameFailed = "Failed to change username"
    public var userDelete = "Delete user"
    public var userDeleteTitle: @Sendable (_ name: String) -> String = { "Delete \($0)?" }
    public var userDeleteText = "This user will be permanently deleted."
    public var userPrivilegesNote =
        "The user group feature is a work in progress. The user will be unable to administer the instance via "
            + "the UI. We're still auditing all management API endpoints to ensure that they correctly limit access "
            + "to administrators."
    /// `groups.*`: what a group of users is called.
    public var userGroup: @Sendable (_ group: ConfigUserGroup) -> String = { group in
        switch group {
        case .admin: "Administrators"
        case .users: "Users"
        case .readOnly: "Read-only users"
        case .unknown: ""
        }
    }

    public init() {}
}
