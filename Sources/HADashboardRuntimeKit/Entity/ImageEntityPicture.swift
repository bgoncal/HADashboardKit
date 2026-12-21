import Foundation
import HAKit

/// Where an image entity's picture is: the server's image proxy, opened with the token the entity
/// carries, and with its state (when the picture last changed) so that a new picture is a new
/// address. The frontend's `computeImageUrl`, which `more-info-image` shows.
public enum ImageEntityPicture {
    /// The path of the picture on the server, or `nil` while the entity has no token to give.
    public static func path(of entity: HAEntity) -> String? {
        guard let token = DashboardEntityAttributes(entity).string("access_token"), !token.isEmpty else {
            return nil
        }
        var components = URLComponents()
        components.path = "/api/image_proxy/\(entity.entityId)"
        components.queryItems = [
            URLQueryItem(name: "token", value: token),
            URLQueryItem(name: "state", value: entity.state),
        ]
        return components.string
    }
}
