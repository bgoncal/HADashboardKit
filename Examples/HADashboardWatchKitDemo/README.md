# HADashboardWatchKit demo

A small watchOS app that shows the HADashboardWatchKit renderer outside the Home Assistant app. It draws
the home dashboard of the small home in `WatchDashboardPreviewFixtures`; an area or a summary leads to a
second page. No server is needed: what would need one is said in an alert rather than done.

The scheme's test action runs the renderer's own tests. The Xcode project is generated with
[XcodeGen](https://github.com/yonaskolb/XcodeGen) from `project.yml`: edit that, run `xcodegen generate`
in this directory and commit both.
