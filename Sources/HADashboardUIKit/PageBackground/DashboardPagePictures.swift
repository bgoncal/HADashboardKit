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
        guard let data = await context.pictureData(at: address),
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
