import Foundation

/// A picture over or under the rows of an entities card: `PictureHeaderFooterConfig` in the
/// frontend.
public struct HADashboardPictureHeaderFooter: Equatable, Sendable {
    public let image: String
    public let altText: String?
    public let tapAction: HADashboardAction?
    public let holdAction: HADashboardAction?
    public let doubleTapAction: HADashboardAction?

    init?(value: HADashboardValue) {
        guard let image = value["image"]?.stringValue else {
            return nil
        }
        self.image = image
        self.altText = value["alt_text"]?.stringValue
        self.tapAction = HADashboardAction(value: value["tap_action"])
        self.holdAction = HADashboardAction(value: value["hold_action"])
        self.doubleTapAction = HADashboardAction(value: value["double_tap_action"])
    }
}
