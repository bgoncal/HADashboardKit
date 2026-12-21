import Foundation
import HAIconicKit

/// The links the about page lists (`ha-config-info`'s `PAGES`), to pages of Home Assistant's
/// website, in its order.
public enum AboutLink: String, CaseIterable, Sendable {
    case changeLog = "change_log"
    case thanks
    case merch
    case feature
    case bug
    case help
    case license

    /// The page on the website (`documentationUrl`).
    public var url: URL {
        let path = switch self {
        case .changeLog: "/latest-release-notes/"
        case .thanks: "/developers/credits/"
        case .merch: "/merch"
        case .feature: "/feature-requests"
        case .bug: "/issues"
        case .help: "/community"
        case .license: "/developers/license/"
        }
        return URL(string: "https://www.home-assistant.io\(path)")!
    }

    public var icon: MaterialDesignIcons {
        switch self {
        case .changeLog: .newspaperVariantIcon
        case .thanks: .handsPrayIcon
        case .merch: .tshirtCrewIcon
        case .feature: .homeAssistantIcon
        case .bug: .bugIcon
        case .help: .helpIcon
        case .license: .fileDocumentIcon
        }
    }

    /// The colour of the disc the icon sits on in the frontend.
    public var iconColorHex: String {
        switch self {
        case .changeLog: "#4A5963"
        case .thanks: "#3B808E"
        case .merch: "#C65326"
        case .feature: "#0D47A1"
        case .bug: "#F1C447"
        case .help: "#B1345C"
        case .license: "#518C43"
        }
    }
}
