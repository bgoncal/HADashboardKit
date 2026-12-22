import Foundation

/// A page of the voice assistants' or of Home Assistant Cloud's settings, by its address in the
/// frontend (`ha-config-voice-assistants`, `assist-debug`, `ha-config-cloud`), with the query the
/// page reads.
public enum VoiceRoute: Equatable, Sendable {
    /// `/config/voice-assistants`, `/config/voice-assistants/assistants`: the assistants.
    case assistants
    /// `/config/voice-assistants/expose[?assistants=a,b]`: the entities exposed, to some assistants
    /// only when the address names them.
    case expose(assistants: [String])
    /// `/config/voice-assistants/debug[?pipeline=<id>]`: runs a pipeline and shows how the run goes.
    case debugRun(pipelineId: String?)
    /// `/config/voice-assistants/debug/<pipeline id>`: the past runs of a pipeline.
    case debug(pipelineId: String)
    /// `/config/voice-assistants/assist/devices`: the devices that run Assist.
    case assistDevices
    /// `/config/cloud[/<page>]`.
    case cloud(CloudPage)

    private static let voicePrefix = "/config/voice-assistants"
    private static let cloudPrefix = "/config/cloud"

    /// The route of an address of the frontend. `nil` for an address of another part of it.
    public init?(address: String) {
        let parts = address.split(separator: "?", maxSplits: 1, omittingEmptySubsequences: false)
        var path = String(parts.first ?? "")
        while path.count > 1, path.hasSuffix("/") {
            path.removeLast()
        }
        let query = Self.query(parts.count > 1 ? String(parts[1]) : "")

        if path == Self.cloudPrefix {
            self = .cloud(.start)
            return
        }
        if path.hasPrefix(Self.cloudPrefix + "/") {
            let page = path.dropFirst(Self.cloudPrefix.count + 1).split(separator: "/").first.map(String.init) ?? ""
            self = .cloud(CloudPage(rawValue: page) ?? .unknown)
            return
        }
        guard path == Self.voicePrefix || path.hasPrefix(Self.voicePrefix + "/") else {
            return nil
        }
        let tail = path.dropFirst(Self.voicePrefix.count).split(separator: "/").map(String.init)
        switch tail.first {
        case nil, "assistants":
            self = .assistants
        case "expose":
            self = .expose(assistants: (query["assistants"] ?? "").split(separator: ",").map(String.init))
        case "debug":
            if tail.count > 1 {
                self = .debug(pipelineId: tail[1])
            } else {
                self = .debugRun(pipelineId: query["pipeline"].flatMap { $0.isEmpty ? nil : $0 })
            }
        case "assist":
            self = .assistDevices
        default:
            // The frontend's router shows its default page for a page it does not know.
            self = .assistants
        }
    }

    /// Whether the kit draws the route's page. Cloud's pages are not drawn yet: their addresses
    /// are read, so that what leads to them is one known place, and stay the host's to answer.
    public var hasPage: Bool {
        if case .cloud = self {
            return false
        }
        return true
    }

    /// The address of the route, as the frontend writes it.
    public var address: String {
        switch self {
        case .assistants:
            "\(Self.voicePrefix)/assistants"
        case let .expose(assistants):
            assistants.isEmpty
                ? "\(Self.voicePrefix)/expose"
                : "\(Self.voicePrefix)/expose?assistants=\(assistants.joined(separator: ","))"
        case let .debugRun(pipelineId):
            pipelineId.map { "\(Self.voicePrefix)/debug?pipeline=\($0)" } ?? "\(Self.voicePrefix)/debug"
        case let .debug(pipelineId):
            "\(Self.voicePrefix)/debug/\(pipelineId)"
        case .assistDevices:
            "\(Self.voicePrefix)/assist/devices"
        case let .cloud(page):
            page == .unknown ? Self.cloudPrefix : "\(Self.cloudPrefix)/\(page.rawValue)"
        }
    }

    /// The fields of a query, the ones with no value (`historyBack`) with an empty one.
    private static func query(_ text: String) -> [String: String] {
        var fields: [String: String] = [:]
        for field in text.split(separator: "&") {
            let pair = field.split(separator: "=", maxSplits: 1, omittingEmptySubsequences: false)
            guard let name = pair.first.map(String.init), !name.isEmpty else {
                continue
            }
            let value = pair.count > 1 ? String(pair[1]) : ""
            fields[name.removingPercentEncoding ?? name] = value.removingPercentEncoding ?? value
        }
        return fields
    }
}
