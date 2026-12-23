/// What can be placed on a picture.
public enum DashboardPictureElementType: String, CaseIterable, Sendable {
    case actionButton = "action-button"
    case conditional
    case icon
    case image
    case serviceButton = "service-button"
    case stateBadge = "state-badge"
    case stateIcon = "state-icon"
    case stateLabel = "state-label"
    case unknown

    public init(type: String?) {
        self = type.flatMap(DashboardPictureElementType.init(rawValue:)) ?? .unknown
    }
}
