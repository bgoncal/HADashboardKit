import HADashboardRuntimeKit
import Testing

/// The rules of `ha-config-url-form`.
@Suite
struct NetworkURLFormTests {
    private static let urls: HADashboardValue = [
        "internal": "http://192.0.2.10:8123",
        "external": "https://abc.ui.nabu.casa",
        "cloud": "https://abc.ui.nabu.casa",
    ]
    private static let loggedIn: HADashboardValue = [
        "logged_in": true,
        "active_subscription": true,
        "http_use_ssl": false,
        "prefs": ["remote_enabled": true],
    ]

    private static func configuration(external: String? = nil, internal: String? = nil, source: String = "storage")
        -> HADashboardValue {
        [
            "external_url": HADashboardValue(external),
            "internal_url": HADashboardValue(`internal`),
            "config_source": .string(source),
            "components": ["cloud"],
        ]
    }

    @Test
    func loggedInWithoutAnAddressOfItsOwnUsesTheCloud() {
        let form = NetworkURLForm(urls: Self.urls, configuration: Self.configuration(), cloudStatus: Self.loggedIn)
        #expect(form.hasCloud)
        #expect(form.isRemoteEnabled)
        #expect(form.usesCloud)
        #expect(!form.showsCustomExternalURL)
        #expect(!form.showsCustomInternalURL)
        #expect(form.shownExternalURL == "https://abc.ui.nabu.casa")
        #expect(form.shownInternalURL == "http://192.0.2.10:8123")
        #expect(form.showsManageCloud)
        #expect(!form.showsRemoteNotEnabled)
        #expect(!form.offersCloud)
        #expect(form.canEdit)
        #expect(form.saved.external == nil)
        #expect(form.saved.internal == nil)
    }

    @Test
    func turningTheCloudOffAsksForAnAddress() {
        var form = NetworkURLForm(urls: Self.urls, configuration: Self.configuration(), cloudStatus: Self.loggedIn)
        form.setUsesCloud(false)
        #expect(form.showsCustomExternalURL)
        form.customExternalURL = "https://home.example.com"
        form.setInternalAutomatic(false)
        form.customInternalURL = ""
        #expect(form.saved.external == "https://home.example.com")
        // An emptied address is handed back to Home Assistant.
        #expect(form.saved.internal == nil)
        #expect(form.isValid)
        form.customExternalURL = "home"
        #expect(!form.isValid)
    }

    @Test
    func loggedOutTheAddressIsTypedAndATrialOffered() {
        let form = NetworkURLForm(
            urls: ["internal": "http://192.0.2.10:8123", "external": .null, "cloud": .null],
            configuration: Self.configuration(internal: "http://192.0.2.10:8123"),
            cloudStatus: ["logged_in": false, "http_use_ssl": false]
        )
        #expect(!form.hasCloud)
        #expect(form.showsCustomExternalURL)
        #expect(form.showsCustomInternalURL)
        #expect(form.offersCloud)
        #expect(form.shownExternalURL.isEmpty)
        #expect(form.saved.internal == "http://192.0.2.10:8123")
    }

    @Test
    func remoteNotEnabledIsSaid() {
        let form = NetworkURLForm(
            urls: Self.urls,
            configuration: Self.configuration(),
            cloudStatus: ["logged_in": true, "active_subscription": true, "prefs": ["remote_enabled": false]]
        )
        #expect(form.showsRemoteNotEnabled)
        #expect(!form.showsManageCloud)
    }

    @Test
    func settingsWrittenInYAMLCannotBeChanged() {
        let form = NetworkURLForm(urls: Self.urls, configuration: Self.configuration(source: "yaml"), cloudStatus: nil)
        #expect(!form.canEdit)
        #expect(NetworkURLForm(urls: nil, configuration: Self.configuration(source: "default"), cloudStatus: nil)
            .canEdit)
    }

    @Test
    func aCertificateWantsAnHTTPSNameForTheLocalAddress() {
        let status: HADashboardValue = ["logged_in": false, "http_use_ssl": true]
        func form(_ internalURL: HADashboardValue) -> NetworkURLForm {
            NetworkURLForm(
                urls: ["internal": internalURL, "external": .null, "cloud": .null],
                configuration: Self.configuration(),
                cloudStatus: status
            )
        }
        #expect(form(.null).showsHTTPSError)
        #expect(form("http://homeassistant.local:8123").showsHTTPSError)
        #expect(form("https://192.0.2.10:8123").showsHTTPSError)
        #expect(!form("https://home.example.com").showsHTTPSError)
        #expect(!NetworkURLForm(urls: nil, configuration: nil, cloudStatus: nil).showsHTTPSError)
    }

    @Test
    func placeholdersFollowTheHTTPServer() {
        let form = NetworkURLForm(urls: nil, configuration: nil, cloudStatus: nil)
        #expect(form.placeholderParts(http: nil) == ("http", ""))
        #expect(form.placeholderParts(http: HTTPConfigState(stable: ["server_port": 8123])) == ("http", ":8123"))
        #expect(form.placeholderParts(http: HTTPConfigState(stable: ["server_port": 80])) == ("http", ""))
        let secure = HTTPConfigState(stable: ["server_port": 443, "ssl_certificate": "/ssl/fullchain.pem"])
        #expect(form.placeholderParts(http: secure) == ("https", ""))
        let fallback = HTTPConfigState(stable: [:], defaultConfig: ["server_port": 8123])
        #expect(form.placeholderParts(http: fallback) == ("http", ":8123"))
    }

    @Test
    func whatAnAddressIs() {
        #expect(NetworkURLForm.isValid(""))
        #expect(NetworkURLForm.isValid("http://192.0.2.10:8123"))
        #expect(NetworkURLForm.isValid("https://home.example.com"))
        #expect(!NetworkURLForm.isValid("home.example.com"))
        #expect(!NetworkURLForm.isValid("ftp://home.example.com"))
    }

    @Test
    func hidesWhatLooksLikeAHost() {
        #expect(NetworkURLForm.obfuscated("https://abc123.ui.nabu.casa") == "https://•••••••••••••••••.ui.nabu.casa")
        #expect(NetworkURLForm.obfuscated("http://192.168.1.20:8123") == "http://•••.•••.•.••:8123")
        #expect(NetworkURLForm.obfuscated("https://home.example.com") == "https://••••.•••••••.•••")
        #expect(NetworkURLForm.obfuscated("") == "")
    }
}
