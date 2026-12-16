import Foundation

/// An entity drawn as a picture, in practice a camera: the frontend's `PictureEntityCardConfig`.
public struct HADashboardPictureEntityCard: Equatable, Sendable {
    public let entity: String
    public let name: HADashboardEntityContent?
    /// A fixed image to show instead of the entity's own.
    public let image: String?
    /// A camera whose picture to show instead of the entity's own.
    public let cameraImage: String?
    public let showsName: Bool
    public let showsState: Bool
    public let tapAction: HADashboardAction?

    public init?(value: HADashboardValue) {
        guard let entity = value["entity"]?.stringValue else {
            return nil
        }
        self.entity = entity
        self.name = HADashboardEntityContent(name: value["name"])
        self.image = value["image"]?.stringValue
        self.cameraImage = value["camera_image"]?.stringValue
        self.showsName = value["show_name"]?.boolValue ?? true
        self.showsState = value["show_state"]?.boolValue ?? true
        self.tapAction = HADashboardAction(value: value["tap_action"])
    }
}
