public extension EntityFilterRules {
    /// The card shown, with the entities that passed in place of whatever it had.
    static func innerCard(_ card: HADashboardValue?, entities: [HADashboardValue]) -> HADashboardCard {
        var configuration = card?.objectValue ?? [:]
        if configuration["type"] == nil {
            configuration["type"] = "entities"
        }
        configuration["entities"] = .array(entities)
        return HADashboardParser.card(from: .object(configuration))
    }
}
