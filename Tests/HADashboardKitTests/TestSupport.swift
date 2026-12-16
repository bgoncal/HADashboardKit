import Foundation
@testable import HADashboardKit

/// The name of an enum case, with or without a payload, for tests that go through a table of them.
func caseName(_ value: some Any) -> String {
    Mirror(reflecting: value).children.first?.label ?? String(describing: value)
}

/// Facts for conditions to be checked against, from plain dictionaries.
func conditionContext(
    states: [String: String] = [:],
    attributes: [String: [String: String]] = [:],
    viewColumns: Int? = nil,
    screenWidth: Double? = nil,
    userId: String? = nil,
    entityId: String? = nil
) -> HADashboardConditionContext {
    HADashboardConditionContext(
        state: { states[$0] },
        attribute: { attributes[$0]?[$1] },
        viewColumns: viewColumns,
        screenWidth: screenWidth,
        userId: userId,
        entityId: entityId
    )
}

func condition(yaml: String) throws -> HADashboardCondition {
    try HADashboardCondition(value: HADashboardValue(yaml: yaml))
}
