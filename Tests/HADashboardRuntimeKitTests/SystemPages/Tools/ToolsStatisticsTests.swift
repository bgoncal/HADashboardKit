import Foundation
import HADashboardRuntimeKit
import Testing

/// The statistics tool's requests and rules, against `src/data/recorder.ts`,
/// `tools-statistics.ts` and its dialogs.
@Suite
struct ToolsStatisticsTests {
    private let start = Date(timeIntervalSince1970: 1_797_832_800) // 2026-12-21T06:00:00Z
    private let end = Date(timeIntervalSince1970: 1_797_850_800) // 2026-12-21T11:00:00Z

    // MARK: Requests

    @Test
    func listingAndValidatingRead() {
        // `callWS({type: "recorder/list_statistic_ids", statistic_type: undefined})`
        #expect(SystemPagesServerRequest.statisticIds.call == .read("recorder/list_statistic_ids"))
        #expect(SystemPagesServerRequest.validateStatistics.call == .read("recorder/validate_statistics"))
        let update = SystemPagesServerRequest.updateStatisticsIssues.call
        #expect(update == .write("recorder/update_statistics_issues"))
        #expect(!update.isDestructive)
    }

    @Test
    func updatingMetadataSendsNullsAsTheyAre() {
        let call = SystemPagesServerRequest
            .updateStatisticsMetadata(statisticId: "sensor.a", unit: "W", unitClass: "power").call
        #expect(call == .write(
            "recorder/update_statistics_metadata",
            ["statistic_id": "sensor.a", "unit_of_measurement": "W", "unit_class": "power"]
        ))
        let none = SystemPagesServerRequest
            .updateStatisticsMetadata(statisticId: "sensor.a", unit: nil, unitClass: nil).call
        #expect(none.fields == .object(["statistic_id": "sensor.a", "unit_of_measurement": .null, "unit_class": .null]))
    }

    @Test
    func clearingIsDestructive() {
        let all = SystemPagesServerRequest.clearStatistics(statisticIds: ["sensor.a", "sensor.b"], range: nil).call
        #expect(all.transport == .webSocket(type: "recorder/clear_statistics"))
        #expect(all.fields == ["statistic_ids": ["sensor.a", "sensor.b"]])
        #expect(all.changesServer)
        #expect(all.isDestructive)
        let range = SystemPagesServerRequest
            .clearStatistics(statisticIds: ["sensor.a"], range: DateInterval(start: start, end: end)).call
        #expect(range.fields == [
            "statistic_ids": ["sensor.a"],
            "start_time": "2026-12-21T06:00:00.000Z",
            "end_time": "2026-12-21T11:00:00.000Z",
        ])
        #expect(range.isDestructive)
    }

    @Test
    func statisticsAreAskedOverAStretch() {
        let call = SystemPagesServerRequest.statisticsDuringPeriod(
            start: start,
            end: end,
            statisticIds: ["sensor.a"],
            period: .fiveMinutes,
            types: ["change"]
        ).call
        #expect(call == .read("recorder/statistics_during_period", [
            "start_time": "2026-12-21T06:00:00.000Z",
            "end_time": "2026-12-21T11:00:00.000Z",
            "statistic_ids": ["sensor.a"],
            "period": "5minute",
            "types": ["change"],
        ]))
        let open = SystemPagesServerRequest.statisticsDuringPeriod(
            start: start,
            end: nil,
            statisticIds: ["sensor.a"],
            period: .hour,
            types: nil
        ).call
        #expect(open.fields == [
            "start_time": "2026-12-21T06:00:00.000Z",
            "statistic_ids": ["sensor.a"],
            "period": "hour",
        ])
    }

    @Test
    func adjustingASumIsDestructive() {
        let call = SystemPagesServerRequest
            .adjustStatisticsSum(statisticId: "sensor.a", start: start, adjustment: -1.5, unit: "kWh").call
        #expect(call.transport == .webSocket(type: "recorder/adjust_sum_statistics"))
        #expect(call.fields == [
            "statistic_id": "sensor.a",
            "start_time": "2026-12-21T06:00:00.000Z",
            "adjustment": -1.5,
            "adjustment_unit_of_measurement": "kWh",
        ])
        #expect(call.changesServer)
        #expect(call.isDestructive)
        let unitless = SystemPagesServerRequest
            .adjustStatisticsSum(statisticId: "sensor.a", start: start, adjustment: 2, unit: nil).call
        #expect(unitless.fields.objectValue?["adjustment_unit_of_measurement"] == .some(.null))
    }

    // MARK: Vocabulary

    @Test
    func vocabulariesAreTheFrontends() {
        #expect(StatisticIssueType.allCases.map(\.rawValue) == [
            "no_state", "entity_no_longer_recorded", "entity_not_recorded", "state_class_removed", "units_changed",
            "mean_type_changed", "unknown",
        ])
        #expect(StatisticIssueType(rawValue: "something_new") == .unknown)
        #expect(StatisticMeanType.allCases.map(\.rawValue) == [0, 1, 2, -1])
        #expect(StatisticMeanType(value: 2) == .circular)
        #expect(StatisticMeanType(value: 7) == .unknown)
        #expect(StatisticMeanType(value: nil) == .none)
        #expect(ToolsStatisticsPeriod.allCases.map(\.rawValue) == ["5minute", "hour"])
        #expect(StatisticsUnitsFix.allCases.map(\.rawValue) == ["update", "clear"])
    }

    @Test
    func issuesAreFixedInTheFrontendsOrder() {
        // `FIX_ISSUES_ORDER` and `FIXABLE_ISSUES`
        #expect(StatisticIssueType.allCases.map(\.fixOrder) == [0, 1, 1, 2, 3, 4, 99])
        #expect(StatisticIssueType.allCases.filter(\.isFixable) == [
            .noState, .entityNoLongerRecorded, .stateClassRemoved, .unitsChanged, .meanTypeChanged,
        ])
    }

    // MARK: The list (`_validateStatistics`)

    private let ids: HADashboardValue = [
        [
            "statistic_id": "sensor.energy",
            "statistics_unit_of_measurement": "kWh",
            "source": "recorder",
            "name": .null,
            "has_sum": true,
            "mean_type": 0,
            "unit_class": "energy",
        ],
        [
            "statistic_id": "sensor.changed",
            "statistics_unit_of_measurement": "m³",
            "source": "recorder",
            "has_sum": false,
            "mean_type": 1,
            "unit_class": "volume",
        ],
        [
            "statistic_id": "kitchen_sink:outdoor",
            "statistics_unit_of_measurement": "°C",
            "source": "kitchen_sink",
            "name": "Outdoor temperature",
            "has_sum": false,
            "mean_type": 1,
        ],
    ]

    private let issues: HADashboardValue = [
        "sensor.changed": [
            [
                "type": "units_changed",
                "data": [
                    "statistic_id": "sensor.changed",
                    "state_unit": "W",
                    "state_unit_class": "power",
                    "metadata_unit": "m³",
                    "metadata_unit_class": "volume",
                    "supported_unit": "L, m³",
                ],
            ],
            ["type": "state_class_removed", "data": ["statistic_id": "sensor.changed"]],
        ],
        "sensor.gone": [["type": "no_state", "data": ["statistic_id": "sensor.gone"]]],
        "sensor.mean": [
            [
                "type": "mean_type_changed",
                "data": ["statistic_id": "sensor.mean", "state_mean_type": 2, "metadata_mean_type": 1],
            ],
        ],
    ]

    @Test
    func statisticsAreListedWithTheirIssuesFirst() {
        let statistics = ToolsStatistic.statistics(ids: ids, issues: issues)
        #expect(statistics.map(\.id) == [
            "sensor.changed", "sensor.gone", "sensor.mean", "kitchen_sink:outdoor", "sensor.energy",
        ])
        let energy = statistics.last
        #expect(energy?.hasSum == true)
        #expect(energy?.meanType == StatisticMeanType.none)
        #expect(energy?.unit == "kWh")
        #expect(energy?.unitClass == "energy")
        #expect(energy?.issues.isEmpty == true)
        let outdoor = statistics.first { $0.id == "kitchen_sink:outdoor" }
        #expect(outdoor?.name == "Outdoor temperature")
        #expect(outdoor?.isExternal == true)
        #expect(outdoor?.source == "kitchen_sink")
        // An issue about a statistic the recorder no longer lists adds a row for it.
        let gone = statistics.first { $0.id == "sensor.gone" }
        #expect(gone?.issues.map(\.type) == [.noState])
        #expect(gone?.source == "")
        #expect(gone?.hasSum == false)
    }

    @Test
    func theFirstIssueToFixIsTheLowestInOrder() {
        let changed = ToolsStatistic.statistics(ids: ids, issues: issues).first
        #expect(changed?.issues.map(\.type) == [.unitsChanged, .stateClassRemoved])
        #expect(changed?.issueToFix?.type == .stateClassRemoved)
        #expect(changed?.hasFixableIssue == true)
        let units = changed?.issues.first
        #expect(units?.stateUnit == "W")
        #expect(units?.stateUnitClass == "power")
        #expect(units?.metadataUnit == "m³")
        let notRecorded = ToolsStatistic(
            id: "sensor.x",
            issues: [StatisticIssue(type: .entityNotRecorded, statisticId: "sensor.x")]
        )
        #expect(!notRecorded.hasFixableIssue)
        #expect(ToolsStatistic(id: "sensor.y").issueToFix == nil)
    }

    @Test
    func aMeanTypeIssueSaysFromWhatToWhat() {
        let mean = ToolsStatistic.statistics(ids: ids, issues: issues).first { $0.id == "sensor.mean" }?.issues.first
        #expect(mean?.type == .meanTypeChanged)
        #expect(mean?.stateMeanType == .circular)
        #expect(mean?.metadataMeanType == .arithmetic)
        let new = StatisticIssue(value: ["type": "brand_new", "data": [:]], statisticId: "sensor.z")
        #expect(new?.type == .unknown)
        #expect(new?.rawType == "brand_new")
        #expect(new?.statisticId == "sensor.z")
    }

    // MARK: Fixing a changed unit (`dialog-statistics-fix-units-changed`)

    @Test
    func aChangedUnitIsUpdatedOrCleared() {
        let issue = StatisticIssue(
            type: .unitsChanged,
            statisticId: "sensor.changed",
            stateUnit: "W",
            stateUnitClass: "power",
            metadataUnit: "m³"
        )
        #expect(StatisticsUnitsFix.update.request(for: issue)
            == .updateStatisticsMetadata(statisticId: "sensor.changed", unit: "W", unitClass: "power"))
        #expect(StatisticsUnitsFix.clear.request(for: issue)
            == .clearStatistics(statisticIds: ["sensor.changed"], range: nil))
    }

    // MARK: Adjusting a sum (`dialog-statistics-adjust-sum`)

    private func value(_ hour: Int, minute: Int = 0, minutes: Int = 60, change: Double?) -> ToolsStatisticValue {
        let start = Double((hour * 60 + minute) * 60_000)
        return ToolsStatisticValue(start: start, end: start + Double(minutes * 60_000), change: change)
    }

    @Test
    func periodsAreReadFromAnAnswer() {
        let answer: HADashboardValue = [
            "sensor.a": [
                ["start": 1_797_832_800_000, "end": 1_797_836_400_000, "sum": 52.5, "change": 0.47, "state": .null],
                ["start": 1_797_836_400_000, "end": 1_797_840_000_000, "mean": 20.5, "min": 19, "max": 22],
                ["end": 5],
            ],
        ]
        let values = ToolsStatisticValue.values(of: "sensor.a", in: answer)
        #expect(values.count == 2)
        #expect(values.first?.change == 0.47)
        #expect(values.first?.startDate == start)
        #expect(values.first?.key == "1797832800000-1797836400000")
        #expect(values.last?.mean == 20.5)
        #expect(values.last?.change == nil)
        #expect(ToolsStatisticValue.values(of: "sensor.b", in: answer).isEmpty)
    }

    @Test
    func theDialogOpensOnTheLastFiveMinutes() {
        let now = Date(timeIntervalSince1970: 1_797_850_800 + 7 * 60 + 31)
        #expect(StatisticsSumAdjustment.initialMoment(now: now) == Date(timeIntervalSince1970: 1_797_850_800 + 300))
        let moment = Date(timeIntervalSince1970: 1_797_850_800)
        #expect(StatisticsSumAdjustment.hourRange(around: moment)
            == DateInterval(start: moment.addingTimeInterval(-7200), end: moment.addingTimeInterval(10800)))
        #expect(StatisticsSumAdjustment.fiveMinuteRange(around: moment)
            == DateInterval(start: moment.addingTimeInterval(-600), end: moment.addingTimeInterval(900)))
    }

    @Test
    func smallChangesGetMoreDigits() {
        #expect(StatisticsSumAdjustment.precision(displayPrecision: nil) == 2)
        #expect(StatisticsSumAdjustment.precision(displayPrecision: 1) == 2)
        #expect(StatisticsSumAdjustment.precision(displayPrecision: 3) == 3)
        #expect(StatisticsSumAdjustment.fractionDigits(of: 0.47, precision: 2) == 2)
        #expect(StatisticsSumAdjustment.fractionDigits(of: nil, precision: 2) == 2)
        #expect(StatisticsSumAdjustment.fractionDigits(of: 0, precision: 2) == 2)
        // 0.0004: ceil(-log10) + 1 = 5 digits.
        #expect(StatisticsSumAdjustment.fractionDigits(of: 0.0004, precision: 2) == 5)
        #expect(StatisticsSumAdjustment.fractionDigits(of: -0.0004, precision: 2) == 5)
        #expect(StatisticsSumAdjustment.rounded(0.4703516997, precision: 2) == 0.47)
        #expect(StatisticsSumAdjustment.rounded(0.00041234, precision: 2) == 0.00041)
    }

    @Test
    func theAdjustmentIsTheDifferenceWithTheStoredChange() {
        let chosen = ToolsStatisticValue(start: 1_797_832_800_000, end: 1_797_836_400_000, change: 0.4703516997)
        let request = StatisticsSumAdjustment.request(statisticId: "sensor.a", value: chosen, newValue: 0.25, unit: "")
        #expect(request == .adjustStatisticsSum(
            statisticId: "sensor.a",
            start: start,
            adjustment: 0.25 - 0.4703516997,
            unit: nil
        ))
    }

    @Test
    func adjustmentsMadeHereAreWrittenOverTheAnswer() {
        let values = [value(1, change: 1), value(2, change: 2)]
        let applied = StatisticsSumAdjustment.applying([values[1].key: 9], to: values)
        #expect(applied.map(\.change) == [1, 9])
        #expect(StatisticsSumAdjustment.applying([:], to: values) == values)
    }

    @Test
    func outliersAreTheLargestChanges() {
        // Hour 1 has all twelve five-minute periods: they stand for it. Hour 2 has one: the hour does.
        let hours = [value(1, change: 12), value(2, change: -30)]
        var fiveMinutes = [value(0, minute: 55, minutes: 5, change: 1000)] // the first ever: dropped
        fiveMinutes += (0 ..< 12).map { value(1, minute: $0 * 5, minutes: 5, change: Double($0)) }
        fiveMinutes.append(value(2, minute: 0, minutes: 5, change: 500))
        let outliers = StatisticsSumAdjustment.outliers(hours: hours, fiveMinutes: fiveMinutes)
        #expect(outliers.count == 10)
        #expect(outliers.first?.change == -30)
        #expect(outliers.map(\.change).dropFirst() == [11, 10, 9, 8, 7, 6, 5, 4, 3])
        #expect(StatisticsSumAdjustment.outliers(hours: [], fiveMinutes: fiveMinutes).isEmpty)
    }

    // MARK: Clearing a range (`dialog-statistics-clear-range`)

    @Test
    func theRangeOpensOnTheLastDay() {
        let now = Date(timeIntervalSince1970: 1_797_850_800 + 7 * 60 + 31)
        let range = StatisticsClearRange.initialRange(now: now)
        #expect(range.end == Date(timeIntervalSince1970: 1_797_850_800 + 300))
        #expect(range.duration == 24 * 3600)
        #expect(StatisticsClearRange.isValid(start: range.start, end: range.end))
        #expect(!StatisticsClearRange.isValid(start: range.end, end: range.end))
        #expect(!StatisticsClearRange.isValid(start: range.end, end: range.start))
    }

    @Test
    func thePreviewIsOfTheMeanOrTheChange() {
        #expect(StatisticsClearRange.types(for: .none) == ["change"])
        #expect(StatisticsClearRange.types(for: .arithmetic) == ["mean", "min", "max"])
        #expect(StatisticsClearRange.types(for: .circular) == ["mean", "min", "max"])
    }

    @Test
    func longRangesArePreviewedByTheHour() {
        let threeDays = start.addingTimeInterval(3 * 24 * 3600)
        #expect(StatisticsClearRange.previewPeriod(start: start, end: threeDays) == .fiveMinutes)
        #expect(StatisticsClearRange.previewPeriod(start: start, end: threeDays.addingTimeInterval(1)) == .hour)
        let odd = start.addingTimeInterval(17 * 60 + 12)
        #expect(StatisticsClearRange.periodStart(odd, period: .fiveMinutes) == start.addingTimeInterval(15 * 60))
        #expect(StatisticsClearRange.periodStart(odd, period: .hour) == start)
        #expect(StatisticsClearRange.previewRequest(
            statisticId: "sensor.a",
            start: odd,
            end: end,
            period: .hour,
            meanType: .none
        ) == .statisticsDuringPeriod(start: start, end: end, statisticIds: ["sensor.a"], period: .hour, types: ["change"]))
    }
}
