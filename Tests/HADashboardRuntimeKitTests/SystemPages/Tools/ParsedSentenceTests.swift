import Foundation
import HADashboardRuntimeKit
import Testing

/// The sentences parser's results.
struct ParsedSentenceTests {
    private let turnOn: HADashboardValue = [
        "intent": ["name": "HassTurnOn"], "slots": ["name": "lamp"], "source": "builtin",
    ]

    @Test func resultsKeepTheirOrderAndSayWhatMatched() {
        let results = ParsedSentence.results(
            sentences: ["turn on the lamp", "nonsense", "beyond the answer"],
            language: "en",
            value: ["results": [turnOn, .null]]
        )
        #expect(results == [
            ParsedSentence(sentence: "turn on the lamp", language: "en", result: turnOn),
            ParsedSentence(sentence: "nonsense", language: "en"),
            ParsedSentence(sentence: "beyond the answer", language: "en"),
        ])
        #expect(results.map(\.intent) == ["HassTurnOn", nil, nil])
        #expect(SystemServerRequest.parseSentences(["a"], language: "en").data == [
            "sentences": ["a"], "language": "en",
        ])
    }

    @Test func sentencesAreTheLinesThatSaySomething() {
        #expect(ParsedSentence.sentences(in: "one\n\n  two  \n   \n") == ["one", "two"])
        #expect(ParsedSentence.sentences(in: "").isEmpty)
    }

    @Test(arguments: [
        ("nl", "en", ["en", "nl"], "nl"),
        ("", "pt_BR", ["en", "pt-BR"], "pt-BR"),
        ("", "nl", ["en"], "en"),
        ("", "nl", [], "en"),
    ])
    func theLanguageIsTheRememberedOneThenTheUsers(
        remembered: String,
        user: String,
        supported: [String],
        expected: String
    ) {
        #expect(ParsedSentence.language(remembered: remembered, user: user, supported: supported) == expected)
    }

    @Test func newSentencesGoBeforeTheOlderOnesUnderNumbersOfTheirOwn() {
        var log = ParsedSentenceLog()
        log.add([ParsedSentence(sentence: "a", language: "en"), ParsedSentence(sentence: "b", language: "en")])
        log.add([ParsedSentence(sentence: "a", language: "nl")])
        #expect(log.entries.map(\.parsed.sentence) == ["a", "a", "b"])
        #expect(log.entries.map(\.id) == [3, 1, 2])

        log.clear()
        #expect(log.isEmpty)
        log.add([ParsedSentence(sentence: "c", language: "en")])
        #expect(log.entries.map(\.id) == [4])
    }

    @Test func theDownloadHoldsEveryResult() throws {
        var log = ParsedSentenceLog()
        log.add([
            ParsedSentence(sentence: "turn on the lamp", language: "en", result: turnOn),
            ParsedSentence(sentence: "nonsense", language: "en"),
        ])
        let json = try #require(log.json)
        #expect(json.contains("\"result\" : null"))
        // Reading it back leaves out what is null.
        let value = try HADashboardValue(any: JSONSerialization.jsonObject(with: Data(json.utf8)))
        #expect(value == ["results": [
            ["sentence": "turn on the lamp", "language": "en", "result": turnOn],
            ["sentence": "nonsense", "language": "en"],
        ]])
    }
}
