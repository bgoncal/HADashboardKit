# Instructions for coding agents

What to keep to when changing this repository.

- **A confirmation stays on what it confirms.** Put `.confirmationDialog` directly on the button or
  row that asks, always: never on a page, a `List`, a `Section` or another container around it. The
  system draws the dialog as a popover that points at the view it is attached to, so on a container
  it appears in the wrong place. The same goes for a modifier that wraps one.
  - A row's menu or swipe action that asks first: on that row.
  - Leaving with unsaved changes: on the close button that asks.
  - One dialog for each row of a list: `Binding.asking(_:about:)` presents it from the row asked about.
  - After `.disabled(_:)` on the same view, so the dialog's own buttons are not disabled with it.
  - A swipe action that asks first has no `.destructive` role, which would take the row away before
    the answer.
- **One type per file**, named after it, and a `#Preview` for every view.
