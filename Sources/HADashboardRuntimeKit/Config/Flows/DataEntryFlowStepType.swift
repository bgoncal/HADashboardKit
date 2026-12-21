import Foundation

/// What a step of a data entry flow asks for or says: `type` of the frontend's
/// `DataEntryFlowStep`.
public enum DataEntryFlowStepType: String, CaseIterable, Sendable {
    /// Fields to fill in.
    case form
    /// A choice of where to go next.
    case menu
    /// Something the server is doing, which the flow waits for.
    case progress
    /// A website to finish on, after which the flow goes on.
    case external
    /// The flow is done and made what it was for.
    case createEntry = "create_entry"
    /// The flow stopped, saying why.
    case abort
    case unknown
}
