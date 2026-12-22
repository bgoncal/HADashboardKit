import Foundation

/// A place backups are kept (`BackupAgent`): this system, a network storage of the Supervisor's,
/// or an integration's (Home Assistant Link, a cloud drive).
public struct BackupAgent: Equatable, Identifiable, Sendable {
    /// `<domain>.<name>`, as `backup.local` or `hassio.share_backup`.
    public var id: String
    public var name: String

    public static let coreLocal = "backup.local"
    public static let supervisorLocal = "hassio.local"
    public static let cloud = "cloud.cloud"

    public init(id: String, name: String) {
        self.id = id
        self.name = name
    }

    /// The agents of a `backup/agents/info` answer, sorted as the frontend sorts them.
    public static func list(value: HADashboardValue) -> [BackupAgent] {
        (value["agents"]?.arrayValue ?? []).compactMap { agent in
            guard let id = agent["agent_id"]?.stringValue else {
                return nil
            }
            return BackupAgent(id: id, name: agent["name"]?.stringValue ?? id)
        }
        .sorted { precedes($0.id, $1.id) }
    }

    /// `isLocalAgent`: this system's own disk.
    public static func isLocal(_ id: String) -> Bool {
        id == coreLocal || id == supervisorLocal
    }

    /// `isNetworkMountAgent`: a network storage the Supervisor mounted.
    public static func isNetworkMount(_ id: String) -> Bool {
        domain(of: id) == "hassio" && !isLocal(id)
    }

    /// The integration an agent is of.
    public static func domain(of id: String) -> String {
        id.split(separator: ".", maxSplits: 1).first.map(String.init) ?? id
    }

    /// `compareAgents`: this system first, then network storage, then the others, each by id.
    public static func precedes(_ first: String, _ second: String) -> Bool {
        let ranks = (rank(first), rank(second))
        return ranks.0 == ranks.1 ? first < second : ranks.0 < ranks.1
    }

    private static func rank(_ id: String) -> Int {
        isLocal(id) ? 0 : isNetworkMount(id) ? 1 : 2
    }

    /// `getPreferredAgentForDownload`: this system, else a network storage, else the first.
    public static func preferredForDownload(_ ids: [String]) -> String? {
        ids.first(where: isLocal) ?? ids.first(where: isNetworkMount) ?? ids.first
    }

    /// `computeBackupAgentName` without the words: the name the server gives the agent, with its
    /// integration's before it when several agents are of the same integration. `nil` for this
    /// system, which the page names in its own words.
    public static func name(
        of id: String,
        among agents: [BackupAgent],
        integrationName: (String) -> String
    ) -> String? {
        if isLocal(id) {
            return nil
        }
        let agentDomain = domain(of: id)
        let agentName = agents.first { $0.id == id }?.name
            ?? id.split(separator: ".", maxSplits: 1).last.map(String.init) ?? id
        if isNetworkMount(id) {
            return agentName
        }
        let domainName = integrationName(agentDomain)
        let sameDomain = agents.filter { domain(of: $0.id) == agentDomain }.count
        return sameDomain > 1 ? "\(domainName): \(agentName)" : domainName
    }
}
