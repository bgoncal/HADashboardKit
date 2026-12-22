import Foundation

/// What the backup manager says it is doing (`ManagerStateEvent` of `backup/subscribe_events`).
/// An agent's upload progress, which the same subscription carries, is not one.
public struct BackupManagerEvent: Equatable, Sendable {
    public var managerState: BackupManagerState
    /// How far what it does is: `in_progress`, `completed`, `failed`.
    public var state: String?
    /// The step it is in, as the server names it (`home_assistant`, `upload_to_agents`…).
    public var stage: String?

    public init(managerState: BackupManagerState, state: String? = nil, stage: String? = nil) {
        self.managerState = managerState
        self.state = state
        self.stage = stage
    }

    /// `nil` for an agent's upload progress (it names an `agent_id`) or anything else.
    public init?(value: HADashboardValue) {
        guard value["agent_id"] == nil, let state = value["manager_state"]?.stringValue else {
            return nil
        }
        self.init(
            managerState: BackupManagerState(rawValue: state) ?? .unknown,
            state: value["state"]?.stringValue,
            stage: value["stage"]?.stringValue
        )
    }
}
