import Foundation

/// A row of fixed text beside a name: the frontend's `TextConfig`.
public struct HADashboardTextRow: Equatable, Sendable {
    public let name: String?
    public let icon: String?
    public let text: String

    init?(value: HADashboardValue) {
        guard let text = value["text"]?.stringValue else {
            return nil
        }
        self.text = text
        self.name = value["name"]?.stringValue
        self.icon = value["icon"]?.stringValue
    }
}
