import Foundation

/// The languages a conversation agent takes: every one (the server's `"*"`), or a list.
public enum ConversationLanguages: Equatable, Sendable {
    case all
    case list([String])
}
