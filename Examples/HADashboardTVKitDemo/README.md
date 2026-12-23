# HADashboardTVKit demo

A small tvOS app that shows the HADashboardTVKit renderer outside the Home Assistant app. It draws the
preview home of `TVDashboardPreviewFixtures`: lights, a lock, a thermostat, blinds, a speaker and a
card the television has no view for.

Selecting a tile acts or opens the entity's details, and holding it brings up its menu. No server is
needed: what would need one is said in an alert rather than done.

## Running it

Open `HADashboardTVKitDemo.xcodeproj` and run the `HADashboardTVKitDemo` scheme on a tvOS 17 or later
simulator. To run on an Apple TV, pick a team in the target's Signing & Capabilities.

The scheme's test action runs the renderer's own tests:

```sh
xcodebuild test -project HADashboardTVKitDemo.xcodeproj -scheme HADashboardTVKitDemo \
  -destination 'platform=tvOS Simulator,name=Apple TV'
```

## Changing the project

The Xcode project is generated with [XcodeGen](https://github.com/yonaskolb/XcodeGen) from
`project.yml`, which references the package by its local path (`../..`). Edit `project.yml` rather
than the project, then run `xcodegen generate` in this directory and commit both.
