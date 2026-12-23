import Foundation

/// Why a configuration could not be edited as asked. The text is the frontend's own, which it writes
/// in English for developers; what the user reads comes from the editor's strings.
public enum DashboardConfigEditError: Error, Equatable, Sendable {
    /// What is there is made by a strategy, which writes its own content.
    case insideStrategy(DashboardConfigPath)
    case missingItem(DashboardConfigPath)
    case moveIntoItself(from: DashboardConfigPath, to: DashboardConfigPath)
    case nothingToMove(DashboardConfigPath)
    /// A card is already in the view or the section it was to move to.
    case sameContainer
    /// `edit_view.error_same_url`: another view has the address.
    case sameViewPath(String)
}

extension DashboardConfigEditError: LocalizedError {
    public var errorDescription: String? {
        switch self {
        case let .insideStrategy(path):
            "Cannot edit inside a strategy: \(path)"
        case let .missingItem(path):
            "Cannot edit missing item: \(path)"
        case let .moveIntoItself(from, to):
            "Cannot move \(from) into itself: \(to)"
        case let .nothingToMove(path):
            "Nothing to move at \(path)"
        case .sameContainer:
            "You cannot move a card to the view or section it is in."
        case .sameViewPath:
            "You cannot save a view with the same URL as a different existing view."
        }
    }
}
