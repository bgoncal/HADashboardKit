import Foundation

/// A media player with its transport controls: the frontend's `MediaControlCardConfig`.
public struct HADashboardMediaControlCard: Equatable, Sendable {
    public let entity: String
    public let name: HADashboardEntityContent?

    public init?(value: HADashboardValue) {
        guard let entity = value["entity"]?.stringValue else {
            return nil
        }
        self.entity = entity
        self.name = HADashboardEntityContent(name: value["name"])
    }
}
