import HADashboardRuntimeKit
import Testing

/// The lists the home information's pickers offer, against `ha-currency-picker.ts` and
/// `ha-country-picker.ts`.
@Suite
struct FrontendPickerListsTests {
    @Test
    func currenciesAreTheFrontends() {
        #expect(FrontendCurrencies.codes.count == 157)
        #expect(FrontendCurrencies.codes.prefix(5) == ["AED", "AFN", "ALL", "AMD", "ANG"])
        #expect(FrontendCurrencies.codes.suffix(3) == ["ZAR", "ZMW", "ZWL"])
        #expect(FrontendCurrencies.codes.contains("EUR"))
        #expect(Set(FrontendCurrencies.codes).count == FrontendCurrencies.codes.count)
    }

    @Test
    func countriesAreTheFrontends() {
        #expect(FrontendCountries.codes.count == 249)
        #expect(FrontendCountries.codes.prefix(5) == ["AD", "AE", "AF", "AG", "AI"])
        #expect(FrontendCountries.codes.suffix(3) == ["ZA", "ZM", "ZW"])
        #expect(FrontendCountries.codes.contains("NL"))
        #expect(Set(FrontendCountries.codes).count == FrontendCountries.codes.count)
    }

    @Test
    func theHomeInformationHasAnAddress() {
        #expect(SystemPagesRoute(address: "/config/general") == .general)
        #expect(SystemPagesRoute.general.address == "/config/general")
    }
}
