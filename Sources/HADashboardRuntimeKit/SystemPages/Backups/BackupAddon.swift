import Foundation

/// An app a backup holds (`BackupAddon`), or one it failed to hold (`AddonInfo`).
public struct BackupAddon: Equatable, Identifiable, Sendable {
    public var slug: String
    public var name: String?
    public var version: String?

    public var id: String { slug }

    public init(slug: String, name: String? = nil, version: String? = nil) {
        self.slug = slug
        self.name = name
        self.version = version
    }

    init?(value: HADashboardValue) {
        guard let slug = value["slug"]?.stringValue else {
            return nil
        }
        self.init(slug: slug, name: value["name"]?.stringValue, version: value["version"]?.stringValue)
    }
}
