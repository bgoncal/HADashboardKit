import HADashboardKit

/// The visual editors: the form of every type the frontend has one for, put together from its own
/// schemas (`src/panels/lovelace/editor/config-elements`).
///
/// A schema is written as the frontend writes it, a list of mappings, so that the two can be read
/// side by side; the functions here only save the typing. `label_key` and `helper_key` name the words
/// of a field that does not follow the frontend's `data` and `data_description`.
enum DashboardConfigForms {
    typealias Schema = [HADashboardValue]
}
