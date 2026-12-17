import Foundation

/// An area: the frontend's `AreaCardConfig`.
public struct HADashboardAreaCard: Equatable, Sendable {
    public let area: String
    public let name: String?
    public let color: String?
    public let displayType: HADashboardAreaCardDisplayType
    /// The device classes whose readings the card shows under the name, e.g. `temperature`.
    public let sensorClasses: [String]
    /// The binary sensor device classes the card flags when one is on, e.g. `moisture`.
    public let alertClasses: [String]
    public let isVertical: Bool
    public let features: [HADashboardCardFeature]
    public let tapAction: HADashboardAction?
    public let cameraView: HADashboardCameraView?
    /// The card's shape: `16:9`, `50%` or `1.78`.
    public let aspectRatio: String?
    public let featuresPosition: HADashboardCardFeaturePosition?
    public let excludeEntities: [String]?
    public let imageTapAction: HADashboardAction?

    public init?(value: HADashboardValue) {
        guard let area = value["area"]?.stringValue else {
            return nil
        }
        self.area = area
        self.name = value["name"]?.stringValue
        self.color = value["color"]?.stringValue
        if let type = value["display_type"]?.stringValue {
            self.displayType = HADashboardAreaCardDisplayType(rawValue: type) ?? .unknown
        } else {
            // `show_camera` is the deprecated way to ask for the camera.
            self.displayType = value["show_camera"]?.boolValue == true ? .camera : .picture
        }
        self.sensorClasses = value["sensor_classes"]?.stringArrayValue ?? ["temperature", "humidity"]
        self.alertClasses = value["alert_classes"]?.stringArrayValue ?? ["moisture", "motion"]
        self.isVertical = value["vertical"]?.boolValue ?? false
        self.features = HADashboardCardFeature.list(from: value["features"])
        if let action = HADashboardAction(value: value["tap_action"]) {
            self.tapAction = action
        } else if let path = value["navigation_path"]?.stringValue {
            // From before the card had a tap action of its own.
            self.tapAction = .navigate(path: path, replace: false)
        } else {
            self.tapAction = nil
        }
        self.cameraView = value.word("camera_view", unknown: .unknown)
        self.aspectRatio = value["aspect_ratio"]?.stringValue
        self.featuresPosition = value.word("features_position", unknown: .unknown)
        self.excludeEntities = value["exclude_entities"]?.stringArrayValue
        self.imageTapAction = HADashboardAction(value: value["image_tap_action"])
    }
}
