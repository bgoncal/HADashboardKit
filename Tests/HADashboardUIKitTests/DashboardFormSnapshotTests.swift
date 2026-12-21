#if os(iOS)
import Foundation
@testable import HADashboardUIKit
import SnapshotTesting
import SwiftUI
import Testing
import UIKit

/// Draws a form with a field for each selector a form maps onto the design system, over the
/// preview home, in light and dark. Recorded as the other renderer snapshots are: on an iPhone 17
/// running iOS 27.0.
@Suite(.serialized)
@MainActor
struct DashboardFormSnapshotTests {
    private static let fields = HADashboardFormField.fields([
        ["name": "name", "required": true, "selector": ["text": ["suffix": "id"]]],
        ["name": "notes", "selector": ["text": ["multiline": true]]],
        ["name": "aliases", "selector": ["text": ["multiple": true]]],
        ["name": "level", "selector": ["number": ["min": 0, "max": 100, "unit_of_measurement": "%"]]],
        ["name": "enabled", "selector": ["boolean": [:]]],
        ["name": "mode", "selector": ["select": ["options": ["a", "b", "c", "d", "e", "f"]]]],
        ["name": "days", "selector": ["select": ["options": ["mon", "tue", "wed"], "multiple": true]]],
        ["name": "kind", "selector": ["select": ["mode": "box", "options": [
            ["value": "cloud", "label": "Cloud", "description": "Through the maker's servers."],
            ["value": "local", "label": "Local", "description": "On your network only."],
        ]]]],
        ["name": "at", "selector": ["time": [:]]],
        ["name": "on", "selector": ["date": [:]]],
        ["name": "from", "selector": ["datetime": [:]]],
        ["name": "for", "selector": ["duration": ["enable_day": true]]],
        ["name": "color", "selector": ["color_rgb": [:]]],
        ["name": "white", "selector": ["color_temp": ["unit": "kelvin"]]],
        ["name": "icon", "selector": ["icon": [:]]],
        ["name": "light", "selector": ["entity": ["filter": ["domain": "light"]]]],
        ["name": "area", "selector": ["area": [:]]],
        ["name": "target", "selector": ["target": [:]]],
        ["name": "actions", "selector": ["action": [:]]],
        ["name": "upload", "selector": ["file": ["accept": "*"]]],
    ])

    private static let data: [String: HADashboardValue] = [
        "name": "garden",
        "aliases": ["backyard", "lawn"],
        "level": 40,
        "enabled": true,
        "mode": "c",
        "days": ["tue"],
        "kind": "local",
        "at": "07:30:00",
        "on": "2026-12-21",
        "from": "2026-12-21 18:30:00",
        "for": ["days": 1, "hours": 2, "minutes": 30, "seconds": 0],
        "color": [255, 160, 0],
        "white": 4000,
        "icon": "mdi:flower",
        "target": ["entity_id": ["light.desk"]],
        "light": "light.reading",
        "actions": [["action": "light.turn_on"]],
    ]

    @Test func everySelector() async {
        let view = ScrollView {
            DashboardFormView(fields: Self.fields, data: .constant(Self.data), errors: ["name": "already_exists"])
                .padding(DesignSystem.Spaces.two)
        }
        .environmentObject(DashboardSnapshotFixtures.context)
        .environment(\.locale, Locale(identifier: "en_US"))
        .environment(\.timeZone, TimeZone(identifier: "UTC") ?? .gmt)
        for style in [UIUserInterfaceStyle.light, .dark] {
            let image = await DashboardSnapshotRenderer.image(
                of: view,
                style: style,
                width: DashboardSnapshotRenderer.phone.width,
                height: 1900
            )
            assertSnapshot(
                of: image,
                as: .image(precision: 0.99, perceptualPrecision: 0.98, scale: DashboardSnapshotRenderer.scale),
                named: "every-selector-\(style == .light ? "light" : "dark")"
            )
        }
    }
}
#endif
