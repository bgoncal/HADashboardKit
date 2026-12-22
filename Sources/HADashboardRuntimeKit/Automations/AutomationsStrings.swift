import Foundation

/// The words of the automation, script and scene editors, the traces and the blueprints. English
/// by default, as the frontend writes them (`src/translations/en.json`); the host sets its
/// translations over them.
/// Held by reference, as the pages' other words are: a view that reads them from the environment
/// then carries a pointer rather than every word, which on a phone's main thread is the difference
/// between a form that opens and a stack that overflows.
public final class AutomationsStrings: @unchecked Sendable {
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
