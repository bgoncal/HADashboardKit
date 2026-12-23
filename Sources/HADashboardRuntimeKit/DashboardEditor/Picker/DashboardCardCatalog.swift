import Foundation
import HADashboardKit

/// The cards "By card" of the card picker offers, in the frontend's groups (`lovelace-cards.ts` and
/// `hui-card-picker.ts`).
@MainActor
public struct DashboardCardCatalog {
    /// One kind of card in the picker.
    public struct Entry: Identifiable, Equatable, Sendable {
        public let type: DashboardCardType
        public let name: String
        public let description: String
        /// Whether a preview says what the card is; the others are described.
        public let showsPreview: Bool

        public var id: String {
            type.rawValue
        }
    }

    public let suggested: [Entry]
    public let core: [Entry]
    public let energy: [Entry]
    private let words: DashboardFrontendWords

    /// - Parameter suggested: the cards the place they go to asks for first (`suggested_cards`).
    public init(words: DashboardFrontendWords, suggested: [String] = []) {
        self.words = words
        let core = Self.coreTypes.map { Self.entry($0, words) }
        self.suggested = core.filter { suggested.contains($0.type.rawValue) }
        self.core = core
            .filter { !suggested.contains($0.type.rawValue) }
            .sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
        energy = Self.energyTypes.map { Self.entry($0, words) }
    }

    /// The cards a search finds, by what they are called and what they are said to do.
    public func matching(_ search: String) -> [Entry] {
        let terms = search.split(whereSeparator: \.isWhitespace)
        return (suggested + core + energy).filter { entry in
            let text = [entry.type.rawValue, entry.name, entry.description].joined(separator: " ")
            return terms.allSatisfy { text.localizedStandardContains($0) }
        }
    }

    /// What a card of a configuration is called: its type, for a custom one and for one the
    /// frontend has no name for.
    public static func name(ofType type: String?, words: DashboardFrontendWords) -> String {
        guard let type, !type.isEmpty else {
            return ""
        }
        if type.hasPrefix(customPrefix) {
            return String(type.dropFirst(customPrefix.count))
        }
        return words.optional("card.\(type).name") ?? type
    }

    private static func entry(_ type: DashboardCardType, _ words: DashboardFrontendWords) -> Entry {
        Entry(
            type: type,
            name: name(ofType: type.rawValue, words: words),
            description: words.optional("card.\(type.rawValue).description")
                ?? words.text("cardpicker.no_description"),
            showsPreview: !withoutPreview.contains(type)
        )
    }

    private static let customPrefix = "custom:"

    static let coreTypes: [DashboardCardType] = [
        .alarmPanel, .button, .calendar, .clock, .date, .entities, .entity, .gauge, .glance, .historyGraph,
        .distribution, .statisticsGraph, .statistic, .humidifier, .light, .map, .markdown, .mediaControl, .picture,
        .pictureElements, .pictureEntity, .pictureGlance, .plantStatus, .sensor, .thermostat, .weatherForecast, .area,
        .tile, .conditional, .entityFilter, .grid, .horizontalStack, .iframe, .logbook, .verticalStack, .todoList,
        .timerList, .heading, .shortcut, .alert,
    ]

    static let energyTypes: [DashboardCardType] = [
        .energyDateSelection, .energyDistribution, .energyUsageGraph, .energySolarGraph, .energyGasGraph,
        .energyHeatGraph, .energyWaterGraph, .powerSourcesGraph, .energySourcesTable, .energyDevicesGraph,
        .energyDevicesDetailGraph, .energySankey, .powerSankey, .waterSankey, .waterFlowSankey,
        .waterDevicesDetailGraph, .waterDevicesGraph, .gasDevicesGraph, .gasDevicesDetailGraph, .gasSankey,
        .gasFlowSankey, .heatDevicesGraph, .heatDevicesDetailGraph, .heatSankey, .energySolarConsumedGauge,
        .energySelfSufficiencyGauge, .energyGridNeutralityGauge, .energyGridBalance, .energyCarbonGauge,
        .energyCompare,
    ]

    private static let withoutPreview: Set<DashboardCardType> = Set(energyTypes)
        .subtracting([.energyDateSelection])
        .union([
            .statisticsGraph, .conditional, .entityFilter, .grid, .horizontalStack, .iframe, .logbook,
            .verticalStack, .todoList, .timerList,
        ])
}
