import HADashboardUIKit
import SwiftUI

/// What the fixture server answers about Home Assistant Cloud.
public enum DashboardCloudPreviewFixtures {
    /// `cloud/status` with nobody signed in, as the demo server answers it.
    public static let loggedOut: HADashboardValue = .object([
        "auto_login": .null, "logged_in": false, "cloud": "disconnected", "http_use_ssl": false,
    ])

    /// `cloud/status` of someone signed in with a subscription, Alexa switched on and Google off.
    public static let loggedIn: HADashboardValue = [
        "logged_in": true, "cloud": "connected", "email": "paulus@example.com", "http_use_ssl": false,
        "active_subscription": true, "alexa_registered": true, "google_registered": false,
        "prefs": ["alexa_enabled": true, "google_enabled": false, "remote_enabled": true],
    ]
}
