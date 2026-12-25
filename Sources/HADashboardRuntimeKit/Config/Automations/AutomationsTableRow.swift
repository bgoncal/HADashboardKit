import Foundation

/// An automation, a scene or a script as its page lists it (`ha-automation-picker`,
/// `ha-scene-dashboard`, `ha-script-picker`).
public struct AutomationsTableRow: Identifiable, Equatable, Sendable {
    public var id: String {
        entityId
    }

    public let entityId: String
    public let name: String
    public let areaName: String?
    public let categoryId: String?
    public let labelIds: [String]
    /// When an automation or a script last ran, or a scene was last activated.
    public let lastTriggered: Date?
    /// An automation that is on; a scene or a script is always.
    public let isEnabled: Bool
    public let isUnavailable: Bool

    public init(
        entityId: String,
        name: String,
        areaName: String? = nil,
        categoryId: String? = nil,
        labelIds: [String] = [],
        lastTriggered: Date? = nil,
        isEnabled: Bool = true,
        isUnavailable: Bool = false
    ) {
        self.entityId = entityId
        self.name = name
        self.areaName = areaName
        self.categoryId = categoryId
        self.labelIds = labelIds
        self.lastTriggered = lastTriggered
        self.isEnabled = isEnabled
        self.isUnavailable = isUnavailable
    }

    /// The row as the entity's state has it now, which moves on after the table was built. Without
    /// a state it stays as the table has it.
    public func following(_ live: AutomationsLiveState?, of kind: ConfigAutomationKind) -> AutomationsTableRow {
        guard let live else {
            return self
        }
        return AutomationsTableRow(
            entityId: entityId,
            name: name,
            areaName: areaName,
            categoryId: categoryId,
            labelIds: labelIds,
            lastTriggered: live.lastRun(of: kind),
            isEnabled: live.isEnabled(of: kind),
            isUnavailable: live.isUnavailable
        )
    }

    public func matches(_ query: String) -> Bool {
        let query = query.trimmingCharacters(in: .whitespaces)
        guard !query.isEmpty else {
            return true
        }
        return [name, entityId, areaName].compactMap { $0 }.contains { $0.localizedStandardContains(query) }
    }
}
