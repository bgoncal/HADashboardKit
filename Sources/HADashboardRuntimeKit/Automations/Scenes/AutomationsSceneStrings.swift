import Foundation

/// The scene editor's words. English by default, as the frontend writes them
/// (`ui.panel.config.scene.editor.*`, `ui.panel.config.scene.picker.*`).
public struct AutomationsSceneStrings: Sendable {
    /// `editor.default_name`.
    public var newScene = "New scene"
    /// `editor.name`.
    public var name = "Name"
    /// `editor.icon`.
    public var icon = "Icon"
    /// `editor.missing_name`.
    public var missingName = "Name is required"
    /// `editor.load_error_not_editable`.
    public var notEditable = "Only scenes in scenes.yaml are editable."
    /// `editor.review_mode`.
    public var reviewMode = "Review Mode"
    /// `editor.review_mode_detail`.
    public var reviewModeDetail = "You can adjust the scene's details and remove devices or entities. To fully edit, "
        + "switch to Live Edit, which will apply the scene."
    /// `editor.live_edit`.
    public var liveEdit = "Live Edit"
    /// `editor.live_edit_detail`.
    public var liveEditDetail = "In Live Edit, all changes to this scene are applied in real-time to your devices and "
        + "entities."
    /// `editor.enter_live_mode_unsaved`.
    public var enterLiveUnsaved = "Before proceeding to Live Edit, please save your current changes."
    /// `editor.save_before_live`.
    public var saveBeforeLive = "Save and Live Edit"
    /// `editor.switch_to_review_mode`.
    public var switchToReview = "Switch to review mode"
    /// `editor.unsaved_confirm_title`.
    public var unsavedTitle = "Leave editor?"
    /// `editor.unsaved_confirm_text`.
    public var unsavedText = "Unsaved changes will be lost."
    /// `picker.apply`.
    public var apply = "Apply"
    /// `picker.delete_scene`.
    public var deleteScene = "Delete scene"
    /// `picker.duplicate_scene`.
    public var duplicateScene = "Duplicate scene"
    /// `picker.duplicate`: what a copy's name ends with, in brackets.
    public var duplicateSuffix = "Duplicate"
    /// `picker.delete_confirm_title`.
    public var deleteTitle = "Delete scene?"
    /// `editor.devices.header`.
    public var devicesHeader = "Devices"
    /// `editor.devices.introduction`.
    public var devicesIntroduction = "Add the devices that you want to be included in your scene. Set all entities in "
        + "each device to the state you want for this scene."
    /// `editor.devices.introduction_review`.
    public var devicesIntroductionReview = "To add the devices that you want to be included in your scene switch "
        + "to the Live Edit mode."
    /// `editor.devices.add`.
    public var addDevice = "Add a device"
    /// `editor.entities.header`.
    public var entitiesHeader = "Entities"
    /// `editor.entities.introduction`.
    public var entitiesIntroduction = "Individual entities can be added here."
    /// `editor.entities.introduction_review`.
    public var entitiesIntroductionReview = "To add individual entities to your scene switch to the Live Edit mode."
    /// `editor.devices.delete`.
    public var removeDevice = "Remove device"
    /// `editor.entities.delete`.
    public var removeEntity = "Remove entity"
    /// `editor.entities.add`.
    public var addEntity = "Add an entity"
    /// `editor.entities.without_device`.
    public var entitiesWithoutDevice = "Entities"

    public init() {}
}
