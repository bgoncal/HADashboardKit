import HADashboardKit

/// What can be done with a dashboard whose editor was opened.
public enum DashboardEditPhase: Equatable, Sendable {
    case loading
    /// It could not be read, with what the server said.
    case failed(String?)
    /// It is made by a strategy, given as it is stored, and is edited once it is taken control of.
    case madeByStrategy(HADashboardValue)
    /// It is written in a YAML file, which cannot be changed from here.
    case yaml
    case ready
}
