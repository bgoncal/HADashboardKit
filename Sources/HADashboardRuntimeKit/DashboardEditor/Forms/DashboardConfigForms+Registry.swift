import HADashboardKit

/// Which form edits what.
@MainActor
extension DashboardConfigForms {
    /// The visual editor of a configuration, or why it only has the YAML one.
    static func make(_ kind: DashboardConfigFormKind, _ source: DashboardConfigFormSource)
        -> Result<DashboardConfigForm, DashboardConfigFormProblem> {
        if kind == .condition {
            return condition(source)
        }
        let type = source.string("type")
        if type?.isEmpty ?? kind.requiresType {
            return .failure(DashboardConfigFormProblem(.missingType))
        }
        guard let form = form(kind, type: type, source) else {
            return .failure(DashboardConfigFormProblem(.noEditor(type: type ?? "")))
        }
        return form.problem.map { .failure($0) } ?? .success(form)
    }

    private static func form(
        _ kind: DashboardConfigFormKind,
        type: String?,
        _ source: DashboardConfigFormSource
    ) -> DashboardConfigForm? {
        switch kind {
        case .card: return card(DashboardCardType(type: type), source)
        case .badge: return badge(type ?? "entity", source)
        case .condition: return nil
        case .feature:
            return DashboardCardFeatureType(rawValue: type ?? "").flatMap { feature($0, source) }
        case .row:
            // The rows that are not an entity's have no editor of their own.
            return type.map { $0.hasPrefix("custom:") || specialRows.contains($0) } == true
                ? nil : entityRow(source)
        case .headingBadge:
            switch type ?? "entity" {
            case "entity": return entityHeadingBadge(source)
            case "button": return buttonHeadingBadge(source)
            default: return nil
            }
        case .headerFooter: return type == "graph" ? graphHeaderFooter(source) : nil
        case .element: return element(DashboardPictureElementType(type: type), source)
        case .historyEntity: return historyEntity(source)
        case .statisticEntity: return statisticEntity(source)
        case .distributionEntity: return distributionEntity(source)
        case .glanceEntity: return glanceEntity(source)
        case .pictureGlanceEntity: return pictureGlanceEntity(source)
        case .mapEntity: return mapEntity(source)
        case .section: return section(source)
        case .sectionStrategy: return sectionStrategy(DashboardSectionStrategyType(type: type), source)
        case .view: return view(source)
        case .viewHeader: return viewHeader(source)
        case .viewFooter: return viewFooter(source)
        }
    }

    static let specialRows: Set<String> = [
        "divider", "section", "text", "weblink", "button", "buttons", "attribute", "perform-action",
        "call-service", "cast", "conditional",
    ]

    // One arm for each type.
    // swiftlint:disable:next cyclomatic_complexity function_body_length
    private static func card(_ type: DashboardCardType, _ source: DashboardConfigFormSource)
        -> DashboardConfigForm? {
        switch type {
        case .alarmPanel: alarmPanelCard(source)
        case .alert: alertCard(source)
        case .area: areaCard(source)
        case .button, .entityButton: buttonCard(source)
        case .calendar: calendarCard(source)
        case .clock: clockCard(source)
        case .conditional: conditionalCard(source)
        case .date: dateCard(source)
        case .distribution: distributionCard(source)
        case .emptyState: emptyStateCard(source)
        case .entities: entitiesCard(source)
        case .entity: entityCard(source)
        case .gauge: gaugeCard(source)
        case .glance: glanceCard(source)
        case .grid: gridCard(source)
        case .heading: headingCard(source)
        case .historyGraph: historyGraphCard(source)
        case .horizontalStack, .verticalStack: stackCard(source)
        case .humidifier: humidifierCard(source)
        case .iframe: iframeCard(source)
        case .light: lightCard(source)
        case .logbook: logbookCard(source)
        case .map: mapCard(source)
        case .markdown: markdownCard(source)
        case .mediaControl: mediaControlCard(source)
        case .picture: pictureCard(source)
        case .pictureElements: pictureElementsCard(source)
        case .pictureEntity: pictureEntityCard(source)
        case .pictureGlance: pictureGlanceCard(source)
        case .plantStatus: plantStatusCard(source)
        case .sensor: sensorCard(source)
        case .shortcut: shortcutCard(source)
        case .statistic: statisticCard(source)
        case .statisticsGraph: statisticsGraphCard(source)
        case .thermostat: thermostatCard(source)
        case .tile: tileCard(source)
        case .timerList: timerListCard(source)
        case .todoList, .shoppingList: todoListCard(source)
        case .weatherForecast: weatherCard(source)
        default: energyCard(type, source)
        }
    }
}
