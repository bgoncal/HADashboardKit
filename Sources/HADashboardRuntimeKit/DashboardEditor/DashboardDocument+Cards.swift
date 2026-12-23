import HADashboardKit

/// The edits of cards and badges (`src/panels/lovelace/editor/config-util.ts`). A container is what
/// holds a `cards` list: a view, a section, a stack or a grid.
public extension DashboardDocument {
    /// `addCard`.
    func addingCard(_ card: HADashboardValue, to container: DashboardConfigPath) throws -> DashboardDocument {
        try appending(card, to: container.appending("cards"))
    }

    /// `addCards`.
    func addingCards(_ cards: [HADashboardValue], to container: DashboardConfigPath) throws -> DashboardDocument {
        try updating(container.appending("cards")) { .array(($0?.arrayValue ?? []) + cards) }
    }

    /// `addCardAtPath`: in the place of the only card a header, a footer or a conditional card has,
    /// or at the end of a list.
    func addingCard(_ card: HADashboardValue, at path: DashboardConfigPath) throws -> DashboardDocument {
        path.target == .slot ? try setting(card, at: path) : try appending(card, to: path)
    }

    /// `moveCardToIndex`: within the list the card is in.
    func movingCard(_ card: DashboardConfigPath, toIndex index: Int) throws -> DashboardDocument {
        let list = card.parent
        let last = try count(at: list) - 1
        return try moving(card, to: list.appending(.index(max(min(index, last), 0))))
    }

    /// `moveCardToContainer`: to the end of another view or section.
    func movingCard(
        _ card: DashboardConfigPath,
        to container: DashboardConfigPath
    ) throws -> DashboardDocument {
        guard card.parent != container.appending("cards") else {
            throw DashboardConfigEditError.sameContainer
        }
        guard let value = try value(at: card) else {
            throw DashboardConfigEditError.nothingToMove(card)
        }
        return try addingCard(value, to: container).deleting(card)
    }

    /// `adoptViewLayout`: a card with the place another one has in a view that keeps a place with
    /// each card, such as the sidebar view, and none when the other has none.
    static func adoptingViewLayout(of target: HADashboardValue, card: HADashboardValue) -> HADashboardValue {
        guard var object = card.objectValue else {
            return card
        }
        object["view_layout"] = target.objectValue?["view_layout"]
        return .object(object)
    }

    /// `getCardSectionConfig`: the section a card is directly in, unless a strategy makes it.
    func section(ofCard path: DashboardConfigPath) throws -> HADashboardValue? {
        let container = path.target == .item ? path.parent.parent : path.parent
        guard container.index != nil, container.parent.segments.last == "sections" else {
            return nil
        }
        guard let section = try value(at: container), section["strategy"] == nil else {
            return nil
        }
        return section
    }

    /// `addBadges`.
    func addingBadges(_ badges: [HADashboardValue], to view: DashboardConfigPath) throws -> DashboardDocument {
        try updating(view.appending("badges")) { .array(($0?.arrayValue ?? []) + badges) }
    }

    /// A copy of what is at a place in a list, put right after it.
    func duplicating(_ path: DashboardConfigPath) throws -> DashboardDocument {
        guard let index = path.index, let value = try value(at: path) else {
            throw DashboardConfigEditError.missingItem(path)
        }
        return try inserting(value, at: path.parent.appending(.index(index + 1)))
    }
}
