import Foundation

/// The options of a location selector: whether it asks how far around the place counts, whether
/// that can be changed, and its marker's icon. The frontend's `LocationSelector`.
public struct HADashboardLocationSelector: Equatable, Sendable {
    public let hasRadius: Bool
    public let isRadiusReadOnly: Bool
    public let icon: String?

    /// How wide a place is until its radius is set, in metres.
    public static let defaultRadius: Double = 1000

    public init(hasRadius: Bool = false, isRadiusReadOnly: Bool = false, icon: String? = nil) {
        self.hasRadius = hasRadius
        self.isRadiusReadOnly = isRadiusReadOnly
        self.icon = icon
    }

    init(_ value: HADashboardValue) {
        self.init(
            hasRadius: value.flag("radius"),
            isRadiusReadOnly: value.flag("radius_readonly"),
            icon: value["icon"]?.stringValue
        )
    }
}
