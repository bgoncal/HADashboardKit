import HADashboardUIKit
import SwiftUI

/// The developer tools' Assist tab, the sentences parser (`tools-assist`), drawn the way the app's
/// settings are: sentences, one a line, and how Assist's own agent understands each, without acting
/// on them: the intent it matched and what it filled the slots with, or that nothing matched.
public struct DashboardAssistToolPage<Host: DashboardPanelsHost>: View {
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @ObservedObject private var host: Host
    @State private var sentences: String
    @State private var results: [ParsedSentence] = []
    @State private var isParsing = false
    @State private var error: String?
    private let parsesOnAppear: Bool

    /// - Parameters:
    ///   - sentences: what the editor holds on opening.
    ///   - parses: whether those are parsed on opening.
    public init(host: Host, sentences: String = "", parses: Bool = false) {
        self.host = host
        self._sentences = State(initialValue: sentences)
        self.parsesOnAppear = parses
    }

    private var strings: DashboardSystemStrings {
        panelStrings.system
    }

    private var lines: [String] {
        sentences.split(separator: "\n").map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
    }

    public var body: some View {
        List {
            Section {
                TextEditor(text: $sentences)
                    .autocorrectionDisabled()
                    .frame(minHeight: 100)
                Button {
                    Task {
                        await parse()
                    }
                } label: {
                    HStack {
                        Text(strings.assistParse)
                        if isParsing {
                            Spacer()
                            ProgressView()
                        }
                    }
                }
                .disabled(lines.isEmpty || isParsing)
            } header: {
                Text(strings.assistSentences)
            } footer: {
                if let error {
                    Text(error)
                        .foregroundStyle(Color.haErrorColor)
                } else {
                    Text(strings.assistDescription)
                }
            }
            ForEach(results) { result in
                Section {
                    if let intent = result.intent {
                        LabeledContent(strings.assistIntent, value: intent)
                        ForEach(result.slots.keys.sorted(), id: \.self) { slot in
                            LabeledContent(slot, value: result.slots[slot] ?? "")
                        }
                        if let template = result.template {
                            Text(template)
                                .font(.footnote.monospaced())
                                .foregroundStyle(Color(uiColor: .secondaryLabel))
                        }
                    } else {
                        Text(strings.assistNoMatch)
                            .foregroundStyle(Color(uiColor: .secondaryLabel))
                    }
                } header: {
                    Label {
                        Text(result.sentence)
                            .textCase(nil)
                    } icon: {
                        Image(systemSymbol: result.intent == nil ? .xmarkCircleFill : .checkmarkCircleFill)
                            .foregroundStyle(result.intent == nil ? Color.haErrorColor : Color.haSuccessColor)
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle(strings.assistTitle)
        .navigationBarTitleDisplayMode(.inline)
        .task {
            if parsesOnAppear {
                await parse()
            }
        }
    }

    /// `conversation/agent/homeassistant/debug`, in the server's language.
    private func parse() async {
        let lines = lines
        guard !lines.isEmpty else {
            return
        }
        isParsing = true
        defer { isParsing = false }
        let language = await (try? host.system(.coreConfiguration).get())
            .flatMap { CoreConfiguration(value: $0).language } ?? "en"
        switch await host.system(.parseSentences(lines, language: language)) {
        case let .success(value):
            error = nil
            results = ParsedSentence.results(sentences: lines, value: value)
        case let .failure(failure):
            error = failure.message ?? panelStrings.errorLabel
        }
    }
}

#Preview {
    NavigationStack {
        DashboardAssistToolPage(
            host: DashboardPanelsPreviewHost(),
            sentences: "Turn on the ceiling light",
            parses: true
        )
    }
}
