import Foundation
@testable import HADashboardKit
import Testing

/// The lists of words the frontend gives an option are the cases of the enum that reads it, so
/// a word the frontend adds is found here rather than read as unknown.
struct VocabularyTests {
    private static let words = FrontendSchema.current.unions

    private func expectEveryWord<Word: RawRepresentable & Equatable>(
        of union: String,
        isACaseOf type: Word.Type,
        except unknown: Word
    ) where Word.RawValue == String {
        let words = Self.words[union, default: []]
        #expect(!words.isEmpty, "\(union) is not in the schema")
        for word in words {
            #expect(Word(rawValue: word) != nil, "\(type) has no case for \(word)")
            #expect(Word(rawValue: word) != unknown)
        }
    }

    @Test func theFrontendsWordsAreCases() {
        expectEveryWord(of: "AlarmPanelCardConfigState", isACaseOf: HADashboardAlarmPanelState.self, except: .unknown)
        expectEveryWord(of: "AreaCardDisplayType", isACaseOf: HADashboardAreaCardDisplayType.self, except: .unknown)
        expectEveryWord(of: "ClockCardDatePart", isACaseOf: HADashboardDatePart.self, except: .unknown)
        expectEveryWord(of: "ClockCardDatePreset", isACaseOf: HADashboardDatePreset.self, except: .unknown)
        expectEveryWord(of: "ForecastResolution", isACaseOf: HADashboardForecastResolution.self, except: .unknown)
        expectEveryWord(of: "LIGHT_COLOR_CONTROLS", isACaseOf: HADashboardLightColorControl.self, except: .unknown)
        expectEveryWord(of: "LOCATION_MATCH_MODES", isACaseOf: HADashboardLocationMatchMode.self, except: .unknown)
        expectEveryWord(
            of: "LovelaceCardFeaturePosition",
            isACaseOf: HADashboardCardFeaturePosition.self,
            except: .unknown
        )
        expectEveryWord(of: "TIMESTAMP_RENDERING_FORMATS", isACaseOf: HADashboardTimestampKind.self, except: .unknown)
    }

    @Test func aWordNoEnumKnowsReadsAsUnknownAndAMissingOneAsNothing() {
        let value: HADashboardValue = ["size": "enormous", "sizes": ["cover", "enormous"]]
        let unknown: HADashboardBackgroundSize? = value.word("size", unknown: .unknown)
        let missing: HADashboardBackgroundSize? = value.word("other", unknown: .unknown)
        let several: [HADashboardBackgroundSize]? = value.words("sizes", unknown: .unknown)
        #expect(unknown == .unknown)
        #expect(missing == nil)
        #expect(several == [.cover, .unknown])
    }
}
