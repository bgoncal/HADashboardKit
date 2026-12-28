import HADashboardKit

/// A card moved to the place of another on a dashboard that is being looked at, rather than edited.
///
/// What is on the screen may be older than what the server keeps, so the card only moves when the
/// lists it leaves and goes to are, on the server, still the ones that were drawn.
public struct DashboardCardMove: Equatable, Sendable {
    /// Where the card is.
    public let source: DashboardConfigPath
    /// The place it takes. The card that has it, and those after it, make room.
    public let destination: DashboardConfigPath
    /// The card it was put beside, whose column it goes to in a view that keeps several columns in one
    /// list. `nil` for the one whose place it takes.
    public let neighbor: DashboardConfigPath?

    public init(
        from source: DashboardConfigPath,
        to destination: DashboardConfigPath,
        beside neighbor: DashboardConfigPath? = nil
    ) {
        self.source = source
        self.destination = destination
        self.neighbor = neighbor
    }

    /// Whether a configuration has a card at a place. What a strategy generates is drawn and is not
    /// in the configuration, so none of it can move.
    public static func isCard(at path: DashboardConfigPath, in configuration: HADashboardValue) -> Bool {
        guard path.itemKind == .card, path.index != nil,
              let card = try? DashboardDocument(raw: configuration).value(at: path) else {
            return false
        }
        return card.objectValue != nil
    }

    /// Moves the card on the server.
    ///
    /// - Parameter drawn: The configuration on the screen, which the places are in.
    /// - Returns: Whether the server has the card in its new place.
    @MainActor
    public func save(to store: DashboardEditStore, drawn: HADashboardValue) async -> Bool {
        guard let viewIndex = source.viewIndex else {
            return false
        }
        let session = DashboardEditSession(store: store, viewIndex: viewIndex)
        await session.load()
        guard session.phase == .ready, isStillDrawn(in: session.document, drawn: DashboardDocument(raw: drawn)) else {
            return false
        }
        do {
            try session.apply { try applied(to: $0) }
        } catch {
            return false
        }
        return await session.settle()
    }

    /// The configuration with the card in its new place.
    func applied(to document: DashboardDocument) throws -> DashboardDocument {
        let target = try document.value(at: neighbor ?? destination)
        let moved = try document.moving(source, to: destination)
        // A sidebar view keeps the cards of both its columns in one list, and each card says which
        // column it is in: dropped on a card of the other column, it goes there.
        guard let target, try document.value(at: destination.view)?["type"]?.stringValue == "sidebar",
              let card = try moved.value(at: destination) else {
            return moved
        }
        return try moved.setting(DashboardDocument.adoptingViewLayout(of: target, card: card), at: destination)
    }

    private func isStillDrawn(in document: DashboardDocument, drawn: DashboardDocument) -> Bool {
        [source.parent, destination.parent].allSatisfy { list in
            guard let kept = try? document.value(at: list), let shown = try? drawn.value(at: list) else {
                return false
            }
            return Self.withoutNulls(kept) == Self.withoutNulls(shown)
        }
    }

    /// The server's configuration is read with its nulls, and the one drawn without them.
    private static func withoutNulls(_ value: HADashboardValue) -> HADashboardValue {
        HADashboardValue(any: value.anyValue)
    }
}
