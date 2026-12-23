import HADashboardRuntimeKit
import HADashboardUIKit
import SwiftUI

/// A view of sections being edited (`hui-sections-view`): its header and badges, its sections in the
/// columns they are shown in, the button that creates one, the cards left over from another layout, and
/// its footer.
struct DashboardEditorSections: View {
    @EnvironmentObject private var model: DashboardEditorModel

    let viewIndex: Int
    let view: HADashboardView
    /// The whole width the view has, margins included.
    let width: CGFloat

    var body: some View {
        let path = DashboardConfigPath.view(viewIndex)
        let list = path.appending("sections")
        let sections = model.document.items(in: list)
        let count = (try? model.document.count(at: list)) ?? 0
        let columns = HADashboardColumns(width: width, maxColumns: view.maxColumns)
        // One more, for the button that creates a section.
        let wanted = sections.reduce(1) { $0 + Self.columnSpan($1) }
        let columnCount = columns.count(sectionColumns: min(columns.available, wanted), hasSidebar: false)
        VStack(spacing: HADashboardColumns.rowSpacing) {
            DashboardEditorSlotCard(
                path: path.appending(["header", "card"]),
                place: .header,
                addTitle: model.strings.addTitle
            ) {
                model.addTitle(toView: viewIndex)
            }
            DashboardEditorBadges(viewIndex: viewIndex, isCentered: (view.header?.layout ?? .center) == .center)
            HADashboardGrid(
                columns: columnCount,
                columnSpacing: columns.spacing,
                rowSpacing: HADashboardColumns.rowSpacing
            ) {
                ForEach(sections) { section in
                    let span = min(Self.columnSpan(section), columnCount)
                    DashboardEditorSection(section: section, count: count, columnSpan: span)
                        .haDashboardGridCell(columns: span, rows: nil)
                }
                DashboardEditorCreateSection(viewIndex: viewIndex)
                    .haDashboardGridCell(columns: 1, rows: nil)
            }
            DashboardEditorImportedCards(viewIndex: viewIndex)
            DashboardEditorSlotCard(
                path: path.appending(["footer", "card"]),
                place: .footer,
                addTitle: model.strings.addFooter
            ) {
                model.addCard(to: path.appending(["footer", "card"]))
            }
        }
        .environment(\.dashboardViewColumns, columns.available)
        .padding(.horizontal, columns.spacing)
        .padding(.vertical, HADashboardColumns.rowSpacing)
        .frame(maxWidth: columns.maximumContentWidth(count: columnCount) + columns.spacing * 2)
        .frame(maxWidth: .infinity)
    }

    private static func columnSpan(_ section: DashboardDocumentItem) -> Int {
        max(1, section.value["column_span"]?.intValue ?? 1)
    }
}

#Preview {
    GeometryReader { proxy in
        ScrollView {
            DashboardEditorSections(
                viewIndex: 0,
                view: HADashboardParser.view(from: DashboardEditorDemoFixtures.sectionsView),
                width: proxy.size.width
            )
        }
    }
    .dashboardEditorPreview()
}
