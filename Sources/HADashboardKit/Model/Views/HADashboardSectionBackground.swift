import Foundation

/// The panel a section is drawn on: the frontend's `LovelaceSectionBackgroundConfig`. A section
/// asks for it with `background: true`, for the theme's, or by naming a colour, an opacity or both.
public struct HADashboardSectionBackground: Equatable, Sendable {
    /// A colour of the frontend's by name, or as hex. `nil` is the theme's.
    public let color: String?
    /// 0 to 100. `nil` is the frontend's 50.
    public let opacity: Double?

    /// `DEFAULT_SECTION_BACKGROUND_OPACITY`.
    public static let defaultOpacity = 50.0

    public init(color: String? = nil, opacity: Double? = nil) {
        self.color = color
        self.opacity = opacity
    }

    /// - Parameter value: a section's `background`. `false` and nothing are no background.
    public init?(value: HADashboardValue?) {
        if let isOn = value?.boolValue {
            guard isOn else {
                return nil
            }
            self.init()
        } else if let fields = value?.objectValue {
            self.init(color: fields["color"]?.stringValue, opacity: fields["opacity"]?.doubleValue)
        } else {
            return nil
        }
    }
}
