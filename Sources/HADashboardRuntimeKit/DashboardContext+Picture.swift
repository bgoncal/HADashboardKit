import Foundation

public extension DashboardContext {
    private static let mediaSourcePrefix = "media-source://"
    private static let imageEntityPrefix = "media-source://image/"

    /// Fetches a picture from where the frontend would have the browser fetch it: the server for a path of
    /// its own (`/local/…`) and for its media, and the host it names for any other, which is told nothing
    /// about the user or the server.
    func pictureData(at address: String) async -> Data? {
        if address.hasPrefix(Self.imageEntityPrefix) {
            // An image entity's picture, which the frontend shows as the entity has it.
            let entity = states.entity(String(address.dropFirst(Self.imageEntityPrefix.count)))
            guard let path = entity?.attributes.dictionary["entity_picture"] as? String else {
                return nil
            }
            return await fetchPicture(path)
        }
        if address.hasPrefix(Self.mediaSourcePrefix) {
            guard let resolved = await resolveMediaAddress(address) else {
                return nil
            }
            return await fetchPicture(resolved)
        }
        return await fetchPicture(address)
    }

    private func fetchPicture(_ address: String) async -> Data? {
        if address.hasPrefix("//") {
            // "The page's own scheme", which for the frontend should be this one.
            return await fetchPicture("https:" + address)
        }
        if let url = URL(string: address), let scheme = url.scheme?.lowercased() {
            guard ["http", "https"].contains(scheme) else {
                return nil
            }
            return await loadRemoteImageData(url)
        }
        // A path without its leading slash is under the page's, which is the server's too.
        return await loadImageData(.serverPath(address.hasPrefix("/") ? address : "/" + address))
    }
}
