import Foundation

/// The `picture` card: an image, which can act on a tap. `PictureCardConfig` in the frontend.
public struct HADashboardPictureCard: Equatable, Sendable {
    /// A path on the server or a URL. A picture picked from the media library has no path a
    /// client can read without resolving it, and is left out.
    public let image: String?
    /// The picture however it was written: an address, or something picked from the media library.
    public let imageSource: HADashboardImage?
    /// An `image` or `person` entity whose picture is shown in place of `image`.
    public let imageEntity: String?
    public let altText: String?
    public let tapAction: HADashboardAction?
    public let holdAction: HADashboardAction?
    public let doubleTapAction: HADashboardAction?
    /// The theme the card is drawn in, in place of the dashboard's.
    public let theme: String?

    public init(value: HADashboardValue) {
        self.image = value["image"]?.stringValue
        self.imageSource = HADashboardImage(value: value["image"])
        self.imageEntity = value["image_entity"]?.stringValue
        self.altText = value["alt_text"]?.stringValue
        self.tapAction = HADashboardAction(value: value["tap_action"])
        self.holdAction = HADashboardAction(value: value["hold_action"])
        self.doubleTapAction = HADashboardAction(value: value["double_tap_action"])
        self.theme = value["theme"]?.stringValue
    }
}
