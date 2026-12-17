import Foundation

/// An entity drawn as a picture, in practice a camera: the frontend's `PictureEntityCardConfig`.
public struct HADashboardPictureEntityCard: Equatable, Sendable {
    public let entity: String
    public let name: HADashboardEntityContent?
    /// A fixed image to show instead of the entity's own.
    public let image: String?
    /// The picture however it was written: an address, or something picked from the media library.
    public let imageSource: HADashboardImage?
    /// A camera whose picture to show instead of the entity's own.
    public let cameraImage: String?
    public let showsName: Bool
    public let showsState: Bool
    public let tapAction: HADashboardAction?
    public let showsEntityPicture: Bool?
    public let cameraView: HADashboardCameraView?
    /// A picture for each state the entity can be in, by state.
    public let stateImage: HADashboardValue?
    /// A CSS filter for each state the entity can be in, by state.
    public let stateFilter: HADashboardValue?
    /// The card's shape: `16:9`, `50%` or `1.78`.
    public let aspectRatio: String?
    public let fitMode: HADashboardImageFitMode?
    public let holdAction: HADashboardAction?
    public let doubleTapAction: HADashboardAction?
    /// The theme the card is drawn in, in place of the dashboard's.
    public let theme: String?

    public init?(value: HADashboardValue) {
        guard let entity = value["entity"]?.stringValue else {
            return nil
        }
        self.entity = entity
        self.name = HADashboardEntityContent(name: value["name"])
        self.image = value["image"]?.stringValue
        self.imageSource = HADashboardImage(value: value["image"])
        self.cameraImage = value["camera_image"]?.stringValue
        self.showsName = value["show_name"]?.boolValue ?? true
        self.showsState = value["show_state"]?.boolValue ?? true
        self.tapAction = HADashboardAction(value: value["tap_action"])
        self.showsEntityPicture = value["show_entity_picture"]?.boolValue
        self.cameraView = value.word("camera_view", unknown: .unknown)
        self.stateImage = value["state_image"]
        self.stateFilter = value["state_filter"]
        self.aspectRatio = value["aspect_ratio"]?.stringValue
        self.fitMode = value.word("fit_mode", unknown: .unknown)
        self.holdAction = HADashboardAction(value: value["hold_action"])
        self.doubleTapAction = HADashboardAction(value: value["double_tap_action"])
        self.theme = value["theme"]?.stringValue
    }
}
