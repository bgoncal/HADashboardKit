import Foundation

/// The set-up the frontend starts when a My link needs Zigbee, Z-Wave or Matter and the server has
/// not got it: the protocol's integration, and the `domain` and `brand` the link carried.
public struct MyLinkProtocolSetup: Equatable, Sendable {
    /// `zha`, `zwave_js` or `matter`.
    public let integration: String
    public let domain: String?
    public let brand: String?

    public init(integration: String, domain: String? = nil, brand: String? = nil) {
        self.integration = integration
        self.domain = domain
        self.brand = brand
    }
}
