/// One item of the media a player or the server offers: a folder to open, something to play, or
/// both. The frontend's `MediaPlayerItem`.
public struct MediaBrowseItem: Hashable, Identifiable, Sendable {
    public var id: String {
        "\(contentType)|\(contentId)"
    }

    public let title: String
    public let contentType: String
    public let contentId: String
    public let mediaClass: MediaClass
    /// The class of what it holds, which decides how they are laid out.
    public let childrenMediaClass: MediaClass?
    public let canPlay: Bool
    public let canExpand: Bool
    /// Its picture, as an address on the server or a full one.
    public let thumbnail: String?
    public let children: [MediaBrowseItem]
    /// How many of its children were left out because the player cannot play them.
    public let notShown: Int

    public init(
        title: String,
        contentType: String,
        contentId: String,
        mediaClass: MediaClass,
        childrenMediaClass: MediaClass? = nil,
        canPlay: Bool = false,
        canExpand: Bool = false,
        thumbnail: String? = nil,
        children: [MediaBrowseItem] = [],
        notShown: Int = 0
    ) {
        self.title = title
        self.contentType = contentType
        self.contentId = contentId
        self.mediaClass = mediaClass
        self.childrenMediaClass = childrenMediaClass
        self.canPlay = canPlay
        self.canExpand = canExpand
        self.thumbnail = thumbnail
        self.children = children
        self.notShown = notShown
    }

    /// A folder as a media browser address names it, after the player:
    /// `/media-browser/<player>/<type>,<id>/…`, each part percent-encoded, as the frontend's
    /// `createMediaPanelUrl` writes it. Its title is its id until the folder is read.
    public init?(addressComponent: String) {
        let decoded = addressComponent.removingPercentEncoding ?? addressComponent
        // The id may hold commas of its own: only the first one ends the type.
        guard let comma = decoded.firstIndex(of: ","), decoded.index(after: comma) < decoded.endIndex else {
            return nil
        }
        let contentId = String(decoded[decoded.index(after: comma)...])
        self.init(
            title: contentId,
            contentType: String(decoded[..<comma]),
            contentId: contentId,
            mediaClass: .directory,
            canExpand: true
        )
    }

    /// The folders a media browser address opens on, outermost first: `/media-browser/<player>/…`.
    public static func folders(inAddress address: String?) -> [MediaBrowseItem] {
        let page = (address ?? "").split(separator: "?").first.map(String.init) ?? ""
        return page.split(separator: "/").dropFirst(2).compactMap { MediaBrowseItem(addressComponent: String($0)) }
    }

    /// An item as the server sends it.
    public init?(value: HADashboardValue) {
        guard let title = value["title"]?.stringValue else {
            return nil
        }
        self.init(
            title: title,
            contentType: value["media_content_type"]?.stringValue ?? "",
            contentId: value["media_content_id"]?.stringValue ?? "",
            mediaClass: MediaClass(serverValue: value["media_class"]?.stringValue),
            childrenMediaClass: value["children_media_class"]?.stringValue.map(MediaClass.init(serverValue:)),
            canPlay: value["can_play"]?.boolValue ?? false,
            canExpand: value["can_expand"]?.boolValue ?? false,
            thumbnail: value["thumbnail"]?.stringValue,
            children: value["children"]?.arrayValue?.compactMap(MediaBrowseItem.init(value:)) ?? [],
            notShown: Int(value["not_shown"]?.doubleValue ?? 0)
        )
    }

    /// How its children are laid out: as their class asks, in rows when it is not said.
    public var childrenLayout: MediaBrowseLayout {
        childrenMediaClass?.layout ?? .list
    }
}
