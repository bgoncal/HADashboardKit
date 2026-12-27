import Foundation

/// The `picture-glance` card: a picture under a bar with a title and a few entities.
/// `PictureGlanceCardConfig` in the frontend.
public struct HADashboardPictureGlanceCard: Equatable, Sendable {
    public let entities: [HADashboardPictureGlanceEntity]
    public let title: String?
    public let image: HADashboardImage?
    /// An `image` or `person` entity whose picture is shown.
    public let imageEntity: String?
    /// The camera whose picture is shown.
    public let cameraImage: String?
    public let cameraView: HADashboardCameraView?
    /// A picture for each state the entity can be in, by state.
    public let stateImage: HADashboardValue?
    /// A CSS filter for each state the entity can be in, by state.
    public let stateFilter: HADashboardValue?
    /// The card's shape: `16:9`, `50%` or `1.78`.
    public let aspectRatio: String?
    public let fitMode: HADashboardImageFitMode?
    public let entity: String?
    public let tapAction: HADashboardAction?
    public let holdAction: HADashboardAction?
    public let doubleTapAction: HADashboardAction?
    public let showsState: Bool?
    /// Whether every entity is drawn among those that open their details, also the ones a tap would
    /// switch.
    public let forcesDialog: Bool
    /// The theme the card is drawn in, in place of the dashboard's.
    public let theme: String?

    public init(value: HADashboardValue) {
        self.entities = HADashboardPictureGlanceEntity.list(from: value["entities"])
        self.title = value["title"]?.stringValue
        self.image = HADashboardImage(value: value["image"])
        self.imageEntity = value["image_entity"]?.stringValue
        self.cameraImage = value["camera_image"]?.stringValue
        self.cameraView = value.word("camera_view", unknown: .unknown)
        self.stateImage = value["state_image"]
        self.stateFilter = value["state_filter"]
        self.aspectRatio = value["aspect_ratio"]?.stringValue
        self.fitMode = value.word("fit_mode", unknown: .unknown)
        self.entity = value["entity"]?.stringValue
        self.tapAction = HADashboardAction(value: value["tap_action"])
        self.holdAction = HADashboardAction(value: value["hold_action"])
        self.doubleTapAction = HADashboardAction(value: value["double_tap_action"])
        self.showsState = value["show_state"]?.boolValue
        self.forcesDialog = value["force_dialog"]?.boolValue ?? false
        self.theme = value["theme"]?.stringValue
    }
}
