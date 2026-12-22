import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// Which entities the expose page lists and what it may change, by the frontend's rules.
struct VoiceExposureTests {
    private let exposed = ExposedEntities(value: ["exposed_entities": [
        "light.ceiling": ["conversation": true, "cloud.alexa": true, "cloud.google_assistant": false],
        "light.floor_lamp": ["conversation": true],
        "cover.blinds": ["cloud.alexa": true],
        "switch.coffee": ["conversation": false],
    ]])
    private let entityIds = ["cover.blinds", "light.ceiling", "light.floor_lamp", "lock.door", "switch.coffee"]

    private func cloud(alexaFilter: EntityDomainFilter = EntityDomainFilter()) -> CloudStatus {
        CloudStatus(
            isLoggedIn: true,
            alexaEntities: alexaFilter,
            preferences: CloudPreferences(isGoogleEnabled: false, isAlexaEnabled: true)
        )
    }

    @Test func theDemoServersStatusIsSomeoneNotSignedIn() {
        let status = CloudStatus(value: .object([
            "auto_login": .null, "logged_in": false, "cloud": "disconnected", "http_use_ssl": false,
        ]))
        #expect(!status.isLoggedIn)
        #expect(status.connection == .disconnected)
        #expect(status.autoLogin == nil)
        #expect(status.availableAssistants(components: ["conversation", "cloud"]) == [.assist])
        #expect(status.availableAssistants(components: []) == [])
        #expect(cloud().availableAssistants(components: ["conversation"]) == [.assist, .alexa])
    }

    @Test func onlyWhatIsExposedToAnAvailableAssistantIsListed() {
        let assistOnly = VoiceExposure(exposed: exposed, available: [.assist])
        #expect(assistOnly.rows(entityIds: entityIds) == [
            VoiceExposureRow(entityId: "light.ceiling", assistants: [.assist]),
            VoiceExposureRow(entityId: "light.floor_lamp", assistants: [.assist]),
        ])
        let withAlexa = VoiceExposure(exposed: exposed, cloud: cloud(), available: [.assist, .alexa])
        #expect(withAlexa.rows(entityIds: entityIds).map(\.entityId) == ["cover.blinds", "light.ceiling", "light.floor_lamp"])
        #expect(withAlexa.rows(entityIds: entityIds).first { $0.entityId == "light.ceiling" }?.assistants == [.assist, .alexa])
    }

    @Test func theAddressNarrowsTheListToItsAssistants() {
        let exposure = VoiceExposure(exposed: exposed, cloud: cloud(), available: [.assist, .alexa], filter: [.alexa])
        #expect(exposure.rows(entityIds: entityIds).map(\.entityId) == ["cover.blinds", "light.ceiling"])
        #expect(exposure.actionAssistants == [.alexa])
        #expect(VoiceExposure(exposed: exposed, available: [.assist]).actionAssistants == [.assist])
        #expect(VoiceExposure.assistants(["conversation", "cloud.alexa", "made.up", "unknown"]) == [.assist, .alexa])
    }

    @Test func whatTheYAMLConfigurationExposesIsListedButNotThePagesToChange() {
        let manual = cloud(alexaFilter: EntityDomainFilter(includeDomains: ["lock"]))
        #expect(manual.isAlexaManual)
        #expect(!manual.isGoogleManual)
        let exposure = VoiceExposure(exposed: exposed, cloud: manual, available: [.assist, .alexa])
        #expect(exposure.shownAssistants == [.assist])
        #expect(exposure.rows(entityIds: entityIds) == [
            VoiceExposureRow(entityId: "light.ceiling", assistants: [.assist]),
            VoiceExposureRow(entityId: "light.floor_lamp", assistants: [.assist]),
            VoiceExposureRow(entityId: "lock.door", assistants: [.alexa], manualAssistants: [.alexa]),
        ])
        var filtered = exposure
        filtered.filter = [.alexa]
        #expect(filtered.rows(entityIds: entityIds).map(\.entityId) == ["lock.door"])
    }

    @Test func whatCanStillBeExposedIsWhatIsNotExposedToEveryAssistant() {
        let exposure = VoiceExposure(exposed: exposed, cloud: cloud(), available: [.assist, .alexa])
        #expect(exposure.candidates(entityIds: entityIds) == ["cover.blinds", "light.floor_lamp", "lock.door", "switch.coffee"])
        var assist = exposure
        assist.filter = [.assist]
        #expect(assist.candidates(entityIds: entityIds) == ["cover.blinds", "lock.door", "switch.coffee"])
    }

    @Test func aFilterOfDomainsAndEntitiesPassesAsTheFrontendsDoes() {
        #expect(EntityDomainFilter().isEmpty)
        #expect(EntityDomainFilter().matches("light.a"))
        let include = EntityDomainFilter(includeDomains: ["light"], includeEntities: ["switch.a"])
        #expect(include.matches("light.a") && include.matches("switch.a") && !include.matches("switch.b"))
        let exclude = EntityDomainFilter(excludeDomains: ["light"], excludeEntities: ["switch.a"])
        #expect(!exclude.matches("light.a") && !exclude.matches("switch.a") && exclude.matches("switch.b"))
        let both = EntityDomainFilter(includeDomains: ["light"], includeEntities: ["switch.a"], excludeEntities: ["light.b"])
        #expect(both.matches("light.a") && !both.matches("light.b") && both.matches("switch.a") && !both.matches("fan.a"))
        let excludedDomain = EntityDomainFilter(
            includeEntities: ["light.a"],
            excludeDomains: ["light"],
            excludeEntities: ["switch.a"]
        )
        #expect(excludedDomain.matches("light.a") && !excludedDomain.matches("light.b"))
        #expect(!excludedDomain.matches("switch.a") && excludedDomain.matches("switch.b"))
        let entitiesOnly = EntityDomainFilter(includeEntities: ["light.a"], excludeEntities: ["light.b"])
        #expect(entitiesOnly.matches("light.a") && !entitiesOnly.matches("fan.a"))
        #expect(EntityDomainFilter(value: ["include_domains": ["light"], "exclude_entities": ["light.b"]])
            == EntityDomainFilter(includeDomains: ["light"], excludeEntities: ["light.b"]))
    }

    @Test func aliasesKeepTheEntitysOwnNameFirst() {
        let entry = VoiceEntityEntry(value: .object([
            "entity_id": "light.ceiling", "aliases": .array([.null, "Big light", "Main light"]),
        ]))
        #expect(entry?.aliases == [nil, "Big light", "Main light"])
        #expect(entry?.usesNameAsAlias == true)
        #expect(entry?.writtenAliases == ["Big light", "Main light"])
        #expect(entry?.aliases(usingName: false) == ["Big light", "Main light"])
        #expect(entry?.aliases(written: ["Lamp"]) == [nil, "Lamp"])
        #expect(VoiceEntityEntry.saved(["  Lamp ", "", nil]) == [nil, "Lamp"])
        let entries = VoiceEntityEntry.entries(from: .object([
            "light.a": ["entity_id": "light.a", "aliases": ["Lamp"]], "light.gone": .null,
        ]))
        #expect(entries == ["light.a": VoiceEntityEntry(entityId: "light.a", aliases: ["Lamp"])])
    }
}
