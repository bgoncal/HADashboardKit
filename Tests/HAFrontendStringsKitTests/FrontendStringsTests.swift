@testable import HAFrontendStringsKit
import Testing

/// They share the one place the translations are set in.
@Suite(.serialized)
final class FrontendStringsTests {
    deinit {
        FrontendStrings.translations = .english
    }

    private func translate(_ texts: [String: String], language: String = "nl") {
        FrontendStrings.translations = FrontendTranslations(language: language) { texts[$0] }
    }

    @Test func theyReadInEnglishWithoutAHost() {
        #expect(FrontendStrings.uiCommonSave == "Save")
        #expect(FrontendStrings.uiPanelConfigInfraredDevicesCount(count: 1) == "1 device")
        #expect(FrontendStrings.uiPanelConfigInfraredDevicesCount(count: 2) == "2 devices")
    }

    @Test func theyReadInTheHostsLanguage() {
        translate(["ui.common.save": "Opslaan"])
        #expect(FrontendStrings.uiCommonSave == "Opslaan")
    }

    @Test func aStringWithoutATranslationReadsInEnglish() {
        translate([:])
        #expect(FrontendStrings.uiCommonSave == "Save")
    }

    @Test func pluralsTakeTheFormOfTheHostsLanguage() {
        let polish = "{count} {count, plural, one {urządzenie} few {urządzenia} many {urządzeń} other {urządzenia}}"
        translate(["ui.panel.config.infrared.devices_count": polish], language: "pl")
        #expect(FrontendStrings.uiPanelConfigInfraredDevicesCount(count: 3) == "3 urządzenia")
        #expect(FrontendStrings.uiPanelConfigInfraredDevicesCount(count: 5) == "5 urządzeń")
    }

    @Test func aTranslationMayLeaveOutAnArgument() {
        translate(["ui.panel.config.infrared.devices_online_summary": "{online} online"])
        #expect(FrontendStrings.uiPanelConfigInfraredDevicesOnlineSummary(online: 1, total: 2) == "1 online")
    }

    @Test func aTranslationWithAnUnknownArgumentReadsInEnglish() {
        translate(["ui.common.save": "Guardar {dispositivo}"])
        #expect(FrontendStrings.uiCommonSave == "Save")
    }

    @Test func everyKeyIsListedOnce() {
        #expect(Set(FrontendStrings.keys).count == FrontendStrings.keys.count)
        #expect(FrontendStrings.keys.contains("ui.common.save"))
    }
}
