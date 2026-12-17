import Foundation

/// The `picture-elements` card: a picture with icons, labels and buttons placed over it.
/// `PictureElementsCardConfig` in the frontend.
public struct HADashboardPictureElementsCard: Equatable, Sendable {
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
    public let entity: String?
    public let elements: [HADashboardElement]
    /// The theme the card is drawn in, in place of the dashboard's.
    public let theme: String?
    /// The picture shown instead while the interface is dark.
    public let darkModeImage: HADashboardImage?
    /// A CSS filter put on the picture while the interface is dark.
    public let darkModeFilter: String?

    public init(value: HADashboardValue) {
        self.title = value["title"]?.stringValue
        self.image = HADashboardImage(value: value["image"])
        self.imageEntity = value["image_entity"]?.stringValue
        self.cameraImage = value["camera_image"]?.stringValue
        self.cameraView = value.word("camera_view", unknown: .unknown)
        self.stateImage = value["state_image"]
        self.stateFilter = value["state_filter"]
        self.aspectRatio = value["aspect_ratio"]?.stringValue
        self.entity = value["entity"]?.stringValue
        self.elements = HADashboardElement.list(from: value["elements"])
        self.theme = value["theme"]?.stringValue
        self.darkModeImage = HADashboardImage(value: value["dark_mode_image"])
        self.darkModeFilter = value["dark_mode_filter"]?.stringValue
    }
}
