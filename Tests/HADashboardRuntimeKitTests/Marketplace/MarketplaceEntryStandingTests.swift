@testable import HADashboardRuntimeKit
import Testing

struct MarketplaceEntryStandingTests {
    private static func message(
        _ type: String?,
        state: String = "loaded",
        domain: String = "marketplace",
        others: [String: HADashboardValue] = [:]
    ) -> HADashboardValue {
        var entry: [String: HADashboardValue] = [
            "entry_id": "1", "domain": .string(domain), "title": "Marketplace", "state": .string(state),
        ]
        entry.merge(others) { $1 }
        return [.object(["type": type.map(HADashboardValue.string) ?? .null, "entry": .object(entry)])]
    }

    /// Takes a message in, and expects it to say whether the pages have to read (again).
    private func expect(
        reads: Bool,
        after message: HADashboardValue,
        _ standing: inout MarketplaceEntryStanding,
        sourceLocation: SourceLocation = #_sourceLocation
    ) {
        let isReading = standing.apply(message)
        #expect(isReading == reads, sourceLocation: sourceLocation)
    }

    @Test func readsWhenItLoadsAndWhenTheSubscriptionStartsOver() {
        var standing = MarketplaceEntryStanding()
        #expect(!standing.isLoaded)
        #expect(standing.problem == nil)

        expect(reads: false, after: Self.message(nil, state: "setup_in_progress"), &standing)
        expect(reads: true, after: Self.message("updated"), &standing)
        #expect(standing.isLoaded)
        expect(reads: false, after: Self.message("updated"), &standing)
        expect(reads: true, after: Self.message(nil), &standing)
        expect(reads: false, after: Self.message("updated", state: "not_loaded"), &standing)
        expect(reads: true, after: Self.message("updated"), &standing)
    }

    @Test func leavesTheOtherIntegrationsAlone() {
        var standing = MarketplaceEntryStanding()
        expect(reads: false, after: Self.message(nil, domain: "met"), &standing)
        expect(reads: false, after: [], &standing)
        expect(reads: false, after: .null, &standing)
        #expect(standing == MarketplaceEntryStanding())
    }

    @Test func saysWhatIsWrong() {
        var standing = MarketplaceEntryStanding()
        _ = standing.apply(Self.message(nil, others: ["disabled_by": "user"]))
        #expect(standing.problem == .disabled)
        for state in ["setup_error", "migration_error", "failed_unload"] {
            _ = standing.apply(Self.message("updated", state: state, others: ["reason": "No space left"]))
            #expect(standing.problem == .failed(reason: "No space left"))
        }
        _ = standing.apply(Self.message("updated", state: "setup_error"))
        #expect(standing.problem == .failed(reason: nil))
        _ = standing.apply(Self.message("updated", state: "setup_retry"))
        #expect(standing.problem == nil)
        #expect(standing.isRetrying)
        _ = standing.apply(Self.message("removed"))
        #expect(standing.problem == .removed)
        expect(reads: true, after: Self.message("added"), &standing)
        #expect(standing.problem == nil)
    }

    @Test func readsTheChanges() {
        for change in [MarketplaceEntryChange.added, .updated, .removed] {
            #expect(MarketplaceEntryChange(change.rawValue) == change)
        }
        #expect(MarketplaceEntryChange(nil) == .current)
        #expect(MarketplaceEntryChange("renamed") == .unknown)
    }
}
