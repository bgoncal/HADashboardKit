import Foundation

/// A picture a card is configured with: an address, or something picked from the media
/// browser. The frontend's `string | MediaSelectorValue`.
public struct HADashboardImage: Equatable, Sendable {
    /// The picture's address, when it was written as one.
    public let path: String?
    /// The media the picture was picked as: `media_content_id`, for example
    /// `media-source://image_upload/…`.
    public let mediaContentId: String?
    public let mediaContentType: String?
    /// The media player the picture was browsed from, when it was.
    public let entityId: String?
    /// What the media browser said about the picture when it was picked: its title, its thumbnail.
    public let metadata: HADashboardValue?

    public init(path: String) {
        self.init(path: path, mediaContentId: nil, mediaContentType: nil, entityId: nil, metadata: nil)
    }

    private init(
        path: String?,
        mediaContentId: String?,
        mediaContentType: String?,
        entityId: String?,
        metadata: HADashboardValue?
    ) {
        self.path = path
        self.mediaContentId = mediaContentId
        self.mediaContentType = mediaContentType
        self.entityId = entityId
        self.metadata = metadata
    }

    init?(value: HADashboardValue?) {
        guard let value else {
            return nil
        }
        if let path = value.stringValue {
            self.init(path: path)
            return
        }
        guard value.objectValue != nil else {
            return nil
        }
        self.init(
            path: nil,
            mediaContentId: value["media_content_id"]?.stringValue,
            mediaContentType: value["media_content_type"]?.stringValue,
            entityId: value["entity_id"]?.stringValue,
            metadata: value["metadata"]
        )
    }

    /// What names the picture, whichever way it was written: the address, or the media's id.
    public var source: String? {
        path ?? mediaContentId
    }
}
