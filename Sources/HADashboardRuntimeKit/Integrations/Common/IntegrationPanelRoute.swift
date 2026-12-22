import Foundation

/// The addresses of one integration's panel: each protocol has an enum of its own that conforms,
/// one case per page, read from the frontend's address and written back to it.
public protocol IntegrationPanelRoute: Hashable, Sendable {
    /// The page at an address, when it is one of this panel's.
    init?(address: IntegrationAddress)
    /// The page's address on the server, with the query the page reads.
    var address: String { get }
}

public extension IntegrationPanelRoute {
    /// The page at an address as the frontend writes it (`/config/zha/group/3`).
    init?(address: String) {
        self.init(address: IntegrationAddress(address))
    }
}
