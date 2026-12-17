import Foundation

/// The `iframe` card: a web page inside the dashboard. `IframeCardConfig` in the frontend.
public struct HADashboardIframeCard: Equatable, Sendable {
    public let allowsOpenTopNavigation: Bool?
    /// The card's shape: `16:9`, `50%` or `1.78`.
    public let aspectRatio: String?
    public let disablesSandbox: Bool?
    public let title: String?
    public let allow: String?
    public let url: String
    public let hidesBackground: Bool?

    public init?(value: HADashboardValue) {
        guard let url = value["url"]?.stringValue else {
            return nil
        }
        self.allowsOpenTopNavigation = value["allow_open_top_navigation"]?.boolValue
        self.aspectRatio = value["aspect_ratio"]?.stringValue
        self.disablesSandbox = value["disable_sandbox"]?.boolValue
        self.title = value["title"]?.stringValue
        self.allow = value["allow"]?.stringValue
        self.url = url
        self.hidesBackground = value["hide_background"]?.boolValue
    }
}
