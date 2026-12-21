import HAKit

/// Where the picture of a `picture-elements` card, or of one of its `image` elements, comes from:
/// a camera's still, the picture named for the state its entity is in, an image entity's or a
/// person's picture, or its own picture (`hui-image`).
public enum PictureElementsImage {
    public static func source(
        cameraImage: String?,
        stateImage: HADashboardValue?,
        entity: HAEntity?,
        imageEntityId: String?,
        imageEntity: HAEntity?,
        image: String?
    ) -> DashboardImageSource? {
        if let cameraImage {
            return .camera(entityId: cameraImage)
        }
        if let state = entity?.state, let path = stateImage?[state]?.stringValue {
            return .serverPath(path)
        }
        if imageEntityId != nil, let picture = imageEntity?.attributes.dictionary["entity_picture"] as? String {
            return .serverPath(picture)
        }
        return image.map(DashboardImageSource.serverPath)
    }
}
