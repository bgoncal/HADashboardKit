# HADashboardKit

Read a [Home Assistant](https://www.home-assistant.io/) dashboard (Lovelace) configuration into a
typed Swift model.

That is all it does. It is the dashboard parser of the
[Home Assistant app for Apple platforms](https://github.com/home-assistant/iOS), as a Swift package
that knows nothing about that app, so any project can add it as is.

- **Feature agnostic.** It knows what a dashboard configuration is, not what any app does with
  one. Nothing in it is about a screen, a setting or a product feature.
- **Purpose agnostic.** It does not draw, lay out, localize, talk to a server or generate
  dashboards. The model says what the configuration says, with the frontend's defaults filled in.
  What to do with it is yours to decide: a SwiftUI renderer, a widget, a list of the entities a
  dashboard uses, a check that a dashboard can be shown.

## Requirements

iOS 16, macOS 13, tvOS 16, watchOS 9, visionOS 1. Swift 5.9 or newer. Foundation and
[Yams](https://github.com/jpsim/Yams) (for YAML) are its only dependencies.

## Adding it to a project

**In Xcode:** File › Add Package Dependencies…, enter `https://github.com/bgoncal/HADashboardKit`.

**In a `Package.swift`:**

```swift
dependencies: [
    .package(url: "https://github.com/bgoncal/HADashboardKit.git", from: "0.3.1"),
],
targets: [
    .target(name: "MyTarget", dependencies: ["HADashboardKit"]),
]
```

## Quick start

```swift
import HADashboardKit

let dashboard = try HADashboardParser.dashboard(yaml: """
views:
  - title: Home
    type: sections
    sections:
      - cards:
          - type: heading
            heading: Living room
          - type: tile
            entity: light.ceiling
          - type: custom:mushroom-light-card
            entity: light.lamp
""")

for view in dashboard.views {
    for card in view.allCards {
        switch card.content {
        case let .heading(heading):
            print("heading:", heading)
        case let .tile(tile):
            print("tile for", tile.entity)
        case .unknown:
            // No model for this type. It is still here, with what was written.
            print("unknown:", card.type, card.raw)
        default:
            break
        }
    }
}
```

## Where a dashboard comes from

Every source becomes a `HADashboardValue` tree first (the shape YAML and JSON share), so there is
one parser whatever the dashboard came from:

```
YAML text ─┐
JSON reply ─┼─▶ HADashboardValue ─▶ HADashboardParser ─▶ HADashboard ─▶ you
in memory  ─┘                                             └ HADashboardView
                                                            └ HADashboardSection
                                                              └ HADashboardCard
```

```swift
let dashboard = try HADashboardParser.dashboard(yaml: text)    // a dashboard written by hand
let dashboard = try HADashboardParser.dashboard(json: data)    // the `lovelace/config` WebSocket reply
let dashboard = try HADashboardParser.dashboard(from: value)   // a `HADashboardValue` built in memory
let view = HADashboardParser.view(from: value)                 // one view
let card = HADashboardParser.card(from: value)                 // one card
let card = try HADashboardParser.card(yaml: text)
```

The package does not fetch anything. Ask your server for a dashboard however you talk to it (the
`lovelace/config` WebSocket command, for example with
[HAKit](https://github.com/home-assistant/HAKit)) and hand the reply to the parser.

## What the parser promises

- **It never fails on what is inside a dashboard.** It only throws when the document is not a
  dashboard at all (`HADashboardParserError`: invalid YAML, invalid JSON, or not a mapping).
- **It never drops what it does not know.** A card, badge, feature or row type with no model is
  kept in its place as `.unknown`, with its `type` and its whole configuration in `raw`. An unknown action
  or condition is `.unknown` too. `HADashboardCard.unknownTypes` and `HADashboardView.unknownCardTypes`
  list what was not read into the typed model. They say what the *parser* has no model for, never
  what a renderer can or cannot draw.
- **A missing option takes the frontend's default**, and deprecated spellings are read into the
  current ones, so you only look at one: a tile's `name`, `hide_state` and `state_content` arrive
  as `primary` and `secondary`.
- **Views, sections, cards, badges, features and rows keep their raw configuration** (`raw`), for
  the options the typed model does not carry.

## What is modelled

The model mirrors the frontend's configuration types and is named after them (`HADashboardTileCard`
is `TileCardConfig`).

- **Cards:** `heading`, `tile`, `area`, `home-summary`, `shortcut`, `repairs`, `updates`,
  `discovered-devices`, `markdown`, `empty-state`, `conditional`, `picture-entity`,
  `media-control`, `entities`, `vertical-stack`, `horizontal-stack`, `grid`, `button`, `entity`,
  `glance`, `gauge`, `light`, `thermostat`, `sensor`, `weather-forecast`, `clock`, `picture`,
  `toggle-group`, `alert`, `logbook`, `starting` and `recovery-mode`.
- **Rows of an `entities` card:** entity rows, `divider`, `section`, `text`, `weblink`, `button`,
  `buttons`, `attribute`, `conditional`, and `perform-action` (`call-service`), all in order in
  `HADashboardEntitiesCard.rows`.
- **Badges:** `entity`, `shortcut`, `alert`; heading badges `entity` and `button`.
- **Card features:** `light-brightness`, `cover-open-close`, `target-temperature`, `fan-speed`,
  `alarm-modes`, `lock-commands`, `toggle`, `trend-graph`.
- **Views:** `sections`, `panel`, `masonry`, `sidebar`, with their headers, badges and sidebars.
- **Actions** (`tap_action` and friends), **visibility conditions**, **grid options** and
  **strategy references** (the `strategy:` mapping of a generated dashboard or view, as written).

## Visibility conditions

Conditions are the one piece of behaviour beside the model. `isMet(in:)` answers whether a
condition holds for facts you hand it; it reads no state of its own and decides nothing about what
a hidden card becomes.

```swift
let context = HADashboardConditionContext(
    state: { entityId in states[entityId]?.state },
    screenWidth: 390,
    userId: currentUserId
)
let visible = view.allCards.filter { $0.visibility.areMet(in: context) }
```

## What is not here

| Concern | Whose it is |
|---------|-------------|
| Reading a dashboard from a server | yours |
| Drawing, colours, icons, words | your renderer |
| How big a card is in a grid when its configuration does not say | your renderer (`HADashboardGridOptions.merged(over:)` puts what the configuration says over your defaults) |
| Generating the built-in dashboards (the frontend's strategies) | a strategy resolver of your own: it produces a `HADashboardValue`, which this package parses like any other |

## Adding a card type

1. Add its configuration struct under `Sources/HADashboardKit/Model/Cards`, with an `init(value:)`.
2. Add a case to `HADashboardCardContent` and map its `type` there.

That is the whole change. Its size in a grid, how it is drawn and what words it shows belong to
whoever renders it.

## Building and testing

```bash
swift build
swift test
```

The tests hold the parser to what this page promises: the same model from YAML, JSON and values,
nothing unknown dropped, the frontend's defaults and migrations, every card and row type in its
case, and visibility conditions that hold when the frontend's would.

## License

Apache 2.0, see [LICENSE.md](LICENSE.md).
