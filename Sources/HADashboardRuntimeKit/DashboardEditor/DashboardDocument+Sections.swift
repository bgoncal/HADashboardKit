import HADashboardKit

/// The edits of sections (`src/panels/lovelace/editor/config-util.ts`).
public extension DashboardDocument {
    /// `addSection`.
    func addingSection(_ section: HADashboardValue, to view: DashboardConfigPath) throws -> DashboardDocument {
        try appending(section, to: view.appending("sections"))
    }

    /// `moveSection` to the end of another view.
    func movingSection(_ section: DashboardConfigPath, toView index: Int) throws -> DashboardDocument {
        let sections = DashboardConfigPath.view(index).appending("sections")
        let end = (try? count(at: sections)) ?? 0
        return try moving(section, to: sections.appending(.index(section.parent == sections ? end - 1 : end)))
    }

    /// `duplicateSection`: a copy right after the section.
    func duplicatingSection(_ section: DashboardConfigPath) throws -> DashboardDocument {
        try duplicating(section)
    }

    /// `generateDefaultSection` (`views/default-section.ts`): a grid, with a heading or without.
    ///
    /// - Parameter heading: `section.default_section_title`.
    static func defaultSection(heading: String?) -> HADashboardValue {
        [
            "type": "grid",
            "cards": heading.map { [["type": "heading", "heading": .string($0)]] } ?? [],
        ]
    }

    /// The section with its title written as the heading card it is drawn as. The frontend writes
    /// every section so when it saves (`migrateSectionTitleToHeadingCard`); here it is done only for
    /// the section whose title is acted on, so that the others are saved as they were read. Does
    /// nothing for a section that has no title.
    func migratingSectionTitle(at path: DashboardConfigPath) throws -> DashboardDocument {
        guard let section = try value(at: path), section["strategy"] == nil, let title = section["title"] else {
            return self
        }
        return try updating(path) { section in
            var object = section?.objectValue ?? [:]
            object["title"] = nil
            object["cards"] = .array([["type": "heading", "heading": title]] + (object["cards"]?.arrayValue ?? []))
            return .object(object)
        }
    }

    /// A card dropped where a new section can be made (`_addSectionWithCard` of the sections view):
    /// a section at the end with the card in it, under a heading unless the card is one.
    func movingCardToNewSection(
        _ card: DashboardConfigPath,
        view: DashboardConfigPath,
        defaultHeading: String
    ) throws -> DashboardDocument {
        let isHeading = try value(at: card)?["type"]?.stringValue == "heading"
        let sections = view.appending("sections")
        let section = try sections.appending(.index(count(at: sections)))
        return try addingSection(Self.defaultSection(heading: isHeading ? nil : defaultHeading), to: view)
            .moving(card, to: section.appending(["cards", .index(isHeading ? 0 : 1)]))
    }
}
