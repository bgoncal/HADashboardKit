# HADashboardTVKit

Draws a parsed dashboard on an Apple TV. It is the counterpart of `HADashboardUIKit`, which draws for
touch: both sit on `HADashboardRuntimeKit`, so an entity has the same name, state and colour on either.

```swift
import HADashboardTVKit

TVDashboardView(view: view, theme: theme)
    .environmentObject(context)          // the runtime's DashboardContext

TVEntityDetailsView(entity: context.states.observable(for: "light.ceiling"), theme: theme)
    .environmentObject(context)
```

Whoever shows them feeds the `DashboardContext` its states and carries out what the cards ask through
`context.perform`. `TVDashboardStrings`, in the environment, takes the few words that are only the
television's, in the user's language.

## How it differs from the iOS renderer

- **Everything is made for focus.** A card about one entity is a tile, whichever type of card it is.
  The rest of what it offers is in the entity's details, where every control is a button or a value
  moved in steps (`TVEntityControls`): a slider is no use to a remote.
- **Selecting acts only where that is safe** (`Domain.actsWhenSelected`). A light or a scene acts at
  once; a lock, a cover or a thermostat opens its details. Holding brings up a menu with the details.
  Nothing on a tile says so: `FocusedValues.tvTileActsWhenSelected` tells when to give a hint, and
  `EnvironmentValues.tvTileMenuWasUsed` when to stop.
- **Sections are the whole width of the screen**, one under the other, on a grid of 24 columns, twice
  the browser's: a tile is a quarter of the screen.
- **A card that only shows something takes focus too.** A page scrolls to whatever has it, so what
  could not take it might never come on screen.
- **Pages are not lazy.** A lazy stack guesses the height of what it has not drawn, and the page then
  moves under the focus.
- **It has no design system.** `HADesignSystemKit` is not built for tvOS. Colours come from the
  server's theme through the runtime's `ThemeEngine`; the few components are in `Components/`.

A card there is no view for says so in its place, by its type. `TVDashboardCardView` is the one switch
from a card's type to its view.

Every file is inside `#if os(tvOS)`, which keeps the package's other platforms building.

## Tests

They only build for tvOS, so they run from the demo app's scheme rather than the package's:

```bash
xcodebuild test -project Examples/HADashboardTVKitDemo/HADashboardTVKitDemo.xcodeproj \
  -scheme HADashboardTVKitDemo -destination 'platform=tvOS Simulator,name=Apple TV'
```
