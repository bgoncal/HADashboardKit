import Foundation

/// Where a blueprint comes from, by its source address: the frontend's `getBlueprintSourceType`.
public enum BlueprintSourceType: String, CaseIterable, Sendable {
    /// No source address: written on this server.
    case local
    /// Imported from somewhere else than Home Assistant's own repositories.
    case community
    /// One of Home Assistant's own.
    case homeassistant
    /// A source this package does not know.
    case unknown

    public init(sourceURL: String?) {
        guard let sourceURL, !sourceURL.isEmpty else {
            self = .local
            return
        }
        self = sourceURL.contains("github.com/home-assistant") ? .homeassistant : .community
    }
}
