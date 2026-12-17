import Foundation

/// What is behind a dashboard or one of its views: the frontend's
/// `LovelaceDashboardBackgroundConfig`.
///
/// Written as one string it is a CSS `background` value, as dashboards had it at first; written
/// as a mapping it is a picture and how the picture is laid out.
public struct HADashboardBackground: Equatable, Sendable {
    /// The whole background as CSS, for one written the old way: `center / cover no-repeat
    /// url("/local/wall.png") fixed`, or a colour.
    public let css: String?
    public let image: HADashboardImage?
    /// 0 to 100.
    public let opacity: Double?
    public let size: HADashboardBackgroundSize?
    public let alignment: HADashboardBackgroundAlignment?
    public let `repeat`: HADashboardBackgroundRepeat?
    public let attachment: HADashboardBackgroundAttachment?

    init?(value: HADashboardValue?) {
        guard let value else {
            return nil
        }
        if let css = value.stringValue {
            self.css = css
            self.image = nil
            self.opacity = nil
            self.size = nil
            self.alignment = nil
            self.repeat = nil
            self.attachment = nil
            return
        }
        guard value.objectValue != nil else {
            return nil
        }
        self.css = nil
        self.image = HADashboardImage(value: value["image"])
        self.opacity = value["opacity"]?.doubleValue
        self.size = value.word("size", unknown: .unknown)
        self.alignment = value.word("alignment", unknown: .unknown)
        self.repeat = value.word("repeat", unknown: .unknown)
        self.attachment = value.word("attachment", unknown: .unknown)
    }
}
