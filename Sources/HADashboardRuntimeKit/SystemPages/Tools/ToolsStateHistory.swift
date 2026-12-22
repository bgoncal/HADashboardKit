import Foundation

/// Where the states tool sends to for an entity's history (`entityHistoryUrl`): the history page
/// for the entity, from an hour before a moment.
public enum ToolsStateHistory {
    /// `/history?entity_id=<id>&start_date=<ISO date>`
    public static func address(entityId: String, since date: Date) -> String {
        var query = SystemPagesQuery()
        query.append("entity_id", entityId)
        query.append("start_date", ToolsDate.iso(date.addingTimeInterval(-3600)))
        return query.address("/history")
    }
}
