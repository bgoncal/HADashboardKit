import HADashboardUIKit
import HAKit
import SFSafeSymbols
import SwiftUI

/// A Matter lock's recent events on its device's page (`ha-device-info-matter-lock`), as a section
/// of the page's list: what the lock last did and what its event entities last said, the latest
/// first, each with when; or that there are none. It follows the states as they change.
struct MatterLockEventsSection: View {
    @Environment(\.dashboardIntegrationsStrings) private var integrationsStrings
    @Environment(\.locale) private var locale
    @ObservedObject var states: DashboardStateStore
    let lockEntityId: String
    let eventEntityIds: [String]

    private var strings: DashboardMatterStrings {
        integrationsStrings.matter
    }

    private var events: [MatterLockEvent] {
        MatterLockEvent.recent(
            lock: states.entity(lockEntityId).map { ($0.state, $0.lastChanged) },
            events: eventEntityIds.compactMap { states.entity($0) }.map {
                ($0.attributes.dictionary["event_type"] as? String, $0.lastChanged)
            }
        )
    }

    var body: some View {
        let events = events
        Section(strings.lockEventsTitle) {
            if events.isEmpty {
                Text(strings.lockEventsNoEvents)
                    .foregroundStyle(Color(uiColor: .secondaryLabel))
            }
            ForEach(Array(events.enumerated()), id: \.offset) { _, event in
                Label {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(strings.lockEvent(event.type))
                        Text(event.date.formatted(Date.FormatStyle(date: .numeric, time: .shortened).locale(locale)))
                            .font(.subheadline)
                            .foregroundStyle(Color(uiColor: .secondaryLabel))
                    }
                } icon: {
                    Image(systemSymbol: event.type.symbol)
                        .foregroundStyle(Color(uiColor: .secondaryLabel))
                }
            }
        }
    }
}

extension MatterLockEventType {
    /// The system's symbol that stands for the frontend's icon.
    var symbol: SFSymbol {
        switch self {
        case .lock, .unknown: .lock
        case .unlock: .lockOpen
        case .lockJammed: .exclamationmarkLock
        case .lockFailure: .exclamationmarkCircle
        case .invalidPin: .key
        }
    }
}

#Preview {
    let host = DashboardIntegrationsPreviewFixtures.host()
    return NavigationStack {
        List {
            MatterLockEventsSection(states: host.context.states, lockEntityId: "lock.front_door", eventEntityIds: [])
        }
    }
}
