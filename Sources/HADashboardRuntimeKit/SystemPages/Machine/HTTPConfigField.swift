import Foundation

/// The settings of the HTTP server that can be changed (`HTTP_CONFIG_FIELDS` of `src/data/http.ts`),
/// in the order the frontend lists what changed. The server refuses any other key.
public enum HTTPConfigField: String, CaseIterable, Sendable {
    case serverPort = "server_port"
    case serverHost = "server_host"
    case sslCertificate = "ssl_certificate"
    case sslKey = "ssl_key"
    case sslPeerCertificate = "ssl_peer_certificate"
    case sslPeerCertificateRemote = "ssl_peer_certificate_remote"
    case sslProfile = "ssl_profile"
    case corsAllowedOrigins = "cors_allowed_origins"
    case useXForwardedFor = "use_x_forwarded_for"
    case trustedProxies = "trusted_proxies"
    case useXFrameOptions = "use_x_frame_options"
    case ipBanEnabled = "ip_ban_enabled"
    case loginAttemptsThreshold = "login_attempts_threshold"
}
