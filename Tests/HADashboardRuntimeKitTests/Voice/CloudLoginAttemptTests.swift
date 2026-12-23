import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// What signing in to Home Assistant Cloud sends, one step after another, and that none of it is
/// printed.
struct CloudLoginAttemptTests {
    @Test func theFirstTryChecksWhetherAnotherServerIsSignedIn() {
        let attempt = CloudLoginAttempt(email: " me@example.com ")

        #expect(attempt.request(password: "secret")
            == .cloudLogin(email: "me@example.com", password: "secret", checksConnection: true))
        #expect(attempt.request(code: "123456")
            == .cloudLoginCode(email: "me@example.com", code: "123456", checksConnection: true))
    }

    /// An account with a second factor that is signed in elsewhere: the code sent after "Log in
    /// here" must not check the connection again, or the form asks the same question for ever.
    @Test func theCodeAfterSigningInHereDoesNotCheckAgain() {
        let attempt = CloudLoginAttempt(email: "me@example.com").loggingInHere

        #expect(attempt.request(password: "secret")
            == .cloudLogin(email: "me@example.com", password: "secret", checksConnection: false))
        #expect(attempt.request(code: "123456")
            == .cloudLoginCode(email: "me@example.com", code: "123456", checksConnection: false))
    }

    @Test func lowerCaseKeepsTheRest() {
        #expect(CloudLoginAttempt(email: "Me@Example.com").loggingInHere.lowercased
            == CloudLoginAttempt(email: "me@example.com", checksConnection: false))
    }

    @Test(arguments: [
        ("me@example.com", true), (" me@example.com\n", true), ("me@localhost", true),
        ("", false), ("me", false), ("@example.com", false), ("me@", false), ("a@b@c", false),
    ])
    func addresses(typed: String, isValid: Bool) {
        #expect(CloudEmailAddress.isValid(typed) == isValid)
    }

    @Test func aRequestNeverPrintsWhatItIsSentWith() {
        let requests: [VoiceServerRequest] = [
            .cloudLogin(email: "me@example.com", password: "secret", checksConnection: true),
            .cloudLoginCode(email: "me@example.com", code: "secret", checksConnection: nil),
            .cloudRegister(email: "me@example.com", password: "secret"),
        ]
        for request in requests {
            for text in ["\(request)", String(reflecting: request), "\([request])"] {
                #expect(!text.contains("secret"))
                #expect(!text.contains("example.com"))
            }
        }
        #expect("\(VoiceServerRequest.cloudStatus)" == "cloud/status")
        #expect("\(requests[0])" == "cloud/login")
    }
}
