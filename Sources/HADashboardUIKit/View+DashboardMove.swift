import SwiftUI

public extension View {
    /// Lets the view be dragged to another place. `payload` says which one it is to where it is dropped.
    ///
    /// The system draws a green plus on what is dragged unless it is told that nothing is copied.
    @ViewBuilder
    func dashboardMovable(_ payload: @autoclosure @escaping () -> String) -> some View {
        if #available(iOS 27.0, macOS 26.0, visionOS 27.0, *) {
            draggable(payload())
                .dragConfiguration(DragConfiguration(allowMove: true))
        } else {
            draggable(payload())
        }
    }

    /// Takes what `dashboardMovable(_:)` lets the user drag. `action` returns whether anything moved.
    @ViewBuilder
    func dashboardMoveDestination(
        action: @escaping ([String]) -> Bool,
        isTargeted: @escaping (Bool) -> Void = { _ in }
    ) -> some View {
        let destination = dropDestination(for: String.self) { dropped, _ in
            action(dropped)
        } isTargeted: {
            isTargeted($0)
        }
        if #available(iOS 27.0, macOS 26.0, visionOS 27.0, *) {
            destination.dropConfiguration { _ in DropConfiguration(operation: .move) }
        } else {
            destination
        }
    }
}

#Preview {
    VStack {
        Text(verbatim: "Drag me")
            .dashboardMovable("card")
        Text(verbatim: "Drop here")
            .dashboardMoveDestination { _ in true }
    }
}
