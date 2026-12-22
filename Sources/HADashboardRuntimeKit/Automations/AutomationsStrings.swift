import Foundation

/// The words of the automation, script and scene editors, the traces and the blueprints. English
/// by default, as the frontend writes them (`src/translations/en.json`); the host sets its
/// translations over them.
public struct AutomationsStrings: Sendable {
    /// The editors' own words: their bars, menus, sections and what they ask.
    public var editor = AutomationsEditorStrings()
    /// The words of the triggers, conditions and actions: what each type is called, its fields
    /// and how a row describes it.
    public var elements = AutomationsElementStrings()
    /// The scene editor's words.
    public var scenes = AutomationsSceneStrings()
    /// The traces' words.
    public var traces = AutomationsTraceStrings()
    /// The blueprints' words.
    public var blueprints = AutomationsBlueprintStrings()

    public init() {}
}
