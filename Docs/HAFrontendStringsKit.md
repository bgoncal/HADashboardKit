# HAFrontendStringsKit

The Home Assistant frontend's own strings, each by its key: `ui.common.save` is `FrontendStrings.uiCommonSave`. A string with
arguments or plurals is a function of them.

```swift
Text(FrontendStrings.uiPanelConfigInfraredTitle)
Text(FrontendStrings.uiPanelConfigInfraredDevicesCount(count: devices.count))
```

Use them right where the text is shown. There is no struct to pass on and nothing in the environment.

## Translations

They read in English until the host says where the frontend's translations are. It does that once, before anything is drawn:

```swift
FrontendStrings.translations = FrontendTranslations(language: "nl") { key in
    // The frontend's text of `ui.common.save`, as the frontend writes it, or nil for the English.
}
```

The text is the frontend's ICU message, plurals included. A translation with an argument the English lacks reads in English.

## Adding a string

`FrontendStrings.swift` is generated, with only the strings that are used. Add the key to `Scripts/frontend_strings.txt` and run:

```sh
python3 Scripts/BuildFrontendStrings.py
```

It reads the English from the frontend's `dev` branch, or from a local `en.json` given as its argument. A key the frontend has
dropped is an error. A text the frontend does not have does not belong here: the host passes it in.
