import UIKit

/// The pictures behind a server's pages, fetched once: going from one view to the next keeps the
/// picture they share on screen.
@MainActor
final class DashboardPagePictures {
    /// One for each server's context, for as long as that lives.
    private static let all = NSMapTable<DashboardContext, DashboardPagePictures>.weakToStrongObjects()

    static func pictures(for context: DashboardContext) -> DashboardPagePictures {
        if let pictures = all.object(forKey: context) {
            return pictures
        }
        let pictures = DashboardPagePictures()
        all.setObject(pictures, forKey: context)
        return pictures
    }

    /// Full-screen pictures are large, and few are on screen in turn.
    private static let limit = 4
    /// Longer than any iPhone's or iPad's screen, in pixels.
    private static let longestSide: CGFloat = 2800
    private static let mediaSourcePrefix = "media-source://"
    private static let imageEntityPrefix = "media-source://image/"

    private var pictures: [String: DashboardPagePicture] = [:]
    private var order: [String] = []

    /// One that has been fetched before.
    func picture(at address: String) -> DashboardPagePicture? {
        pictures[address]
    }

    /// Fetches one, unless it has been before. `nil` when it cannot be had or is no picture.
    func load(_ address: String, context: DashboardContext) async -> DashboardPagePicture? {
        if let picture = pictures[address] {
            return picture
        }
        guard let data = await Self.data(at: address, context: context),
              let picture = await Self.picture(from: data) else {
            return nil
        }
        pictures[address] = picture
        order.removeAll { $0 == address }
        order.append(address)
        if order.count > Self.limit {
            pictures[order.removeFirst()] = nil
        }
        return picture
    }

    /// Where the frontend would have the browser fetch it from: the server for a path of its own
    /// (`/local/…`) and for its media, and the host it names for any other, which is told nothing
    /// about the user or the server.
    static func data(at address: String, context: DashboardContext) async -> Data? {
        if address.hasPrefix(imageEntityPrefix) {
            // An image entity's picture, which the frontend shows as the entity has it.
            let entity = context.states.entity(String(address.dropFirst(imageEntityPrefix.count)))
            guard let path = entity?.attributes.dictionary["entity_picture"] as? String else {
                return nil
            }
            return await fetch(path, context: context)
        }
        if address.hasPrefix(mediaSourcePrefix) {
            guard let resolved = await context.resolveMediaAddress(address) else {
                return nil
            }
            return await fetch(resolved, context: context)
        }
        return await fetch(address, context: context)
    }

    private static func fetch(_ address: String, context: DashboardContext) async -> Data? {
        if address.hasPrefix("//") {
            // "The page's own scheme", which for the frontend should be this one.
            return await fetch("https:" + address, context: context)
        }
        if let url = URL(string: address), let scheme = url.scheme?.lowercased() {
            guard ["http", "https"].contains(scheme) else {
                return nil
            }
            return await context.loadRemoteImageData(url)
        }
        // A path without its leading slash is under the page's, which is the server's too.
        return await context.loadImageData(.serverPath(address.hasPrefix("/") ? address : "/" + address))
    }

    private nonisolated static func picture(from data: Data) async -> DashboardPagePicture? {
        guard let image = UIImage(data: data), image.size.width > 0, image.size.height > 0 else {
            return nil
        }
        let scale = longestSide / max(image.size.width, image.size.height)
        // Decoded here, away from the main thread, and no larger than a screen has use for.
        let ready = if scale < 1 {
            await image.byPreparingThumbnail(ofSize: CGSize(
                width: image.size.width * scale,
                height: image.size.height * scale
            ))
        } else {
            await image.byPreparingForDisplay()
        }
        return DashboardPagePicture(image: ready ?? image, size: image.size)
    }
}
