import HADashboardUIKit
import SwiftUI

/// The developer tools' events (`tools-event`), drawn the way the app's settings are: an event to
/// fire, with its data in YAML, and the events of a type to listen to, newest first, each with
/// its data.
public struct DashboardEventsToolPage<Host: DashboardPanelsHost>: View {
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @Environment(\.locale) private var locale
    @ObservedObject private var host: Host
    @State private var eventType = ""
    @State private var eventData = ""
    @State private var subscribeTo: String
    @State private var isListening: Bool
    @State private var events: [ReceivedEvent] = []
    @State private var message: String?

    /// An event that came while listening, numbered in the order it came.
    private struct ReceivedEvent: Identifiable {
        let id: Int
        let value: HADashboardValue
    }

    /// - Parameters:
    ///   - subscribeTo: the event type to listen to on opening.
    ///   - isListening: whether the page listens on opening.
    public init(host: Host, subscribeTo: String = "", isListening: Bool = false) {
        self.host = host
        self._subscribeTo = State(initialValue: subscribeTo)
        self._isListening = State(initialValue: isListening)
    }

    private var strings: DashboardSystemStrings {
        panelStrings.system
    }

    public var body: some View {
        List {
            Section {
                TextField(strings.eventsType, text: $eventType)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)
                VStack(alignment: .leading, spacing: 4) {
                    Text(strings.eventsData)
                        .font(.footnote)
                        .foregroundStyle(Color(uiColor: .secondaryLabel))
                    TextEditor(text: $eventData)
                        .font(.footnote.monospaced())
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                        .frame(minHeight: 80)
                }
                Button(strings.eventsFire) {
                    Task {
                        await fire()
                    }
                }
                .disabled(eventType.trimmingCharacters(in: .whitespaces).isEmpty)
            } header: {
                Text(strings.eventsFire)
            } footer: {
                Text(strings.eventsDescription)
            }
            Section(strings.eventsListen) {
                TextField(strings.eventsSubscribeTo, text: $subscribeTo)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)
                    .disabled(isListening)
                Button(isListening ? strings.eventsStopListening : strings.eventsStartListening) {
                    isListening.toggle()
                }
                if !events.isEmpty {
                    Button(strings.eventsClear, role: .destructive) {
                        events = []
                    }
                }
            }
            if events.isEmpty {
                Section {
                    Text(strings.eventsSubscribePrompt)
                        .foregroundStyle(Color(uiColor: .secondaryLabel))
                }
            }
            ForEach(events.reversed()) { event in
                Section {
                    Text(event.value.displayText)
                        .font(.footnote.monospaced())
                        .textSelection(.enabled)
                } header: {
                    Text(header(of: event))
                        .textCase(nil)
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle(strings.toolsEvents)
        .navigationBarTitleDisplayMode(.inline)
        .task(id: isListening) {
            guard isListening else {
                return
            }
            for await event in host.events(ofType: subscribeTo.trimmingCharacters(in: .whitespaces)) {
                events.append(ReceivedEvent(id: events.count, value: event))
            }
        }
        .alert(
            message ?? "",
            isPresented: Binding(get: { message != nil }, set: {
                if !$0 {
                    message = nil
                }
            })
        ) {
            Button(panelStrings.okLabel, role: .cancel) {}
        }
    }

    /// "Event 3 fired at 12:00:00"
    private func header(of event: ReceivedEvent) -> String {
        let time = event.value["time_fired"]?.stringValue.flatMap(BackupsInfo.date(from:))
            .map { $0.formatted(Date.FormatStyle(date: .omitted, time: .standard).locale(locale)) } ?? ""
        return strings.eventsEventFired("\(event.id)", time)
    }

    /// `fire_event`, with the data read from YAML.
    private func fire() async {
        let type = eventType.trimmingCharacters(in: .whitespaces)
        let data: HADashboardValue
        do {
            let text = eventData.trimmingCharacters(in: .whitespacesAndNewlines)
            data = text.isEmpty ? [:] : try HADashboardValue(yaml: text)
        } catch {
            message = strings.actionsInvalidYAML
            return
        }
        switch await host.system(.fireEvent(type: type, data: data)) {
        case .success:
            message = strings.eventsFired(type)
        case let .failure(error):
            message = error.message ?? panelStrings.errorLabel
        }
    }
}

#Preview {
    NavigationStack {
        DashboardEventsToolPage(host: DashboardPanelsPreviewHost())
    }
}
