import Foundation

/// A media player with its transport controls: the frontend's `MediaControlCardConfig`.
public struct HADashboardMediaControlCard: Equatable, Sendable {
    public let entity: String
    public let name: HADashboardEntityContent?
    /// The theme the card is drawn in, in place of the dashboard's.
    public let theme: String?

    public init?(value: HADashboardValue) {
        guard let entity = value["entity"]?.stringValue else {
            return nil
        }
        self.entity = entity
        self.name = HADashboardEntityContent(name: value["name"])
        self.theme = value["theme"]?.stringValue
    }
}
