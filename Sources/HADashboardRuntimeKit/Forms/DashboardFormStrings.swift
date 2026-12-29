import Foundation

/// The words the fields of a form say that are their own, not the server's: what each kind of
/// target is called, and what a field says when it cannot be filled in here.
public struct DashboardFormStrings: Sendable {
    /// `ui.components.target-picker.type.floors` and its companions.
    public var targetFloor = "Floor"
    public var targetArea = "Area"
    public var targetLabel = "Label"
    public var targetDevice = "Device"
    public var targetEntity = "Entity"
    /// `ui.components.combo-box.unknown_item`: under a value none of the choices is.
    public var unknownItem = "Unknown item"
    /// What a field whose kind has no native version yet says, `%@` being what it is called.
    public var fieldUnavailable = "“%@” has no native version yet."
    /// Under a field written as JSON whose text does not read as JSON.
    public var invalidJSON = "This is not valid JSON."
    /// `ui.components.selectors.location.*`: what the numbers of a place are called, and the
    /// radius's unit.
    public var latitude = "Latitude"
    public var longitude = "Longitude"
    public var radius = "Radius"
    public var meters = "meters"
    /// What the frontend's own selectors (actions, colours, what a card says) and the dashboard
    /// editor say, by the frontend's keys.
    public var words = DashboardFrontendWords.english

    public init() {}
}
