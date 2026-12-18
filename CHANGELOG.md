# Changelog

## 2.0.0.beta6

### Added

- `ActionItems#confirmation_for(label)`: the `data-confirm` text of an action item, or of its form for a `button_to`; nil when it asks nothing. `data-turbo-confirm` does not count.
- `PredicateFilter#predicates`, `#has_predicates?(*labels)` and `#has_no_predicates?`: the predicate labels that a string or numeric filter offers.
- `has_panel?(title)` and `has_no_panel?(title)` on a page, so `have_panel` waits for a panel by title.

## 2.0.0.beta5

### Added

- The `date_input` and `datetime_input` selectors. A theme that shows date inputs as text fields registers them, so a date field gets the date alone.

### Fixed

- A form field and `DateRangeFilter#set` type a Time as `2026-01-31 10:30` into a text field, not as the Time's `to_s`. A native `datetime-local` input still gets `2026-01-31T10:30`, and a date input the date.

## 2.0.0.beta4

### Added

- `have_flash` and `have_no_flash` on a page: `has_no_flash?` passes on a page without the flash container, where `flashes.has_no_flash?` raises.
- `DateRangeFilter` finds inputs whose names end in `_gteq_datetime` and `_lteq_datetime`, and reads and writes `datetime-local` inputs to the minute.

### Fixed

- `DateRangeFilter#set` with a Time writes the date to a date input under rack_test too, not the Time's `to_s`.

## 2.0.0.beta3

### Added

- `AttributesTable#row_keys`: the row keys in page order.
- `AttributesTable#empty?(key)`, `#has_empty_row?(key)` and `#has_no_empty_row?(key)`: whether a row shows ActiveAdmin's empty marker for a blank value.
- `Form#has_input?(name)` and `#has_no_input?(name)`: whether the field of `f.input :name` is on the page. A form that declares its fields takes only declared names.
- `Form#has_submit?(label = nil)` and `#has_no_submit?`: the form's submit button, by label ignoring case.

## 2.0.0.beta2

### Added

- `Panel#status_tags`, `#has_status_tag?(label = nil, status:, type:)` and `#has_no_status_tag?` find the status tags in a panel body, without a cell key. `count:` counts them.
- `Form::FileField#fill` takes an Array of paths for a `multiple` file input.
- `SelectFilter#select_option` and `Form::SelectField#fill` take `search:`, the text a select widget types when it differs from the option label. It reaches `SelectControl#choose_option` only when given, so a widget module that defines `choose_option(scope, label)` keeps working; the native `<select>` ignores it.
- `HasMany::Fieldset#has_remove?` and `#has_no_remove?`: whether the fieldset has a remove link or a delete checkbox.
- `Form::SelectField#selected_options`, `#has_selected?(*labels)` and `#has_no_selected?(*labels)`, for single and multiple selects.
- `Table#footer`, `has_footer?` and `has_no_footer?`: the `<tfoot>` row, such as the totals row of activeadmin_table_footer. `table.footer.cell(:balance)` and `have_cell` read its cells by column key, as on a body row.
- `Filters` returns a `CheckBoxesFilter` for a check_boxes filter (`filter :tier, as: :check_boxes`): `set`, `check`, `uncheck`, `options`, `checked`, and `have_checked`.
- `Scopes#href(label)` and `#hrefs`.
- `HasMany#fieldset(label:)`, `#has_fieldset?(label:)` and `#has_no_fieldset?(label:)` find a fieldset by the label of one of its own fields, ignoring case and formtastic's required marker, also after a validation error wraps the label in `div.field_with_errors`. A nested has_many's labels do not count.
- `have_action_item` and `have_no_action_item` on a page: `has_no_action_item?` passes on a page without the action items container, where `action_items.has_no_item?` raises.
- `BatchActions#click(label)` clicks an action without accepting its confirmation or waiting, for an app that refuses the selection or a spec that handles the confirmation.
- `PaginationInfo` reads the "Showing 1-5 of 12" line: `text`, `range`, `total`, `has_total?` and `has_no_total?`. ActiveAdmin renders it on a single page too, where there is no `Pagination`.
- `have_semantic_errors(message, count: n)` and `have_no_semantic_errors` count the base errors that match one String or Regexp.
- `Form.object_name "name"` sets the prefix of the field names and ids, for a form named after another object.

### Fixed

- `Comments#add` checks for the new comment in the reloaded page, on visible elements only. With `Capybara.automatic_reload` off, it used to raise `ObsoleteNode` on the panel found before the submit. A theme that can hide the panel overrides the private `Comments#reveal_comments(panel)` to show it again: an extension point that does nothing in the gem.
- `Form::Field#required?` is also true when the label holds `<abbr title="required">` and the wrapper is `optional`.
- The form's field prefix skips a control without a key in brackets, such as a hidden `collection_selection[]` before the fields of a custom batch action form.
- A Symbol field key keeps a leading underscore, as formtastic ids it: `field(:_memo)` finds `#customer__memo_input`. Column, row and filter keys still drop it, as ActiveAdmin's `data-column` and `data-row` do.

## 2.0.0.beta1

### Added

- `Table::Row#cell`, `has_cell?` and `Table#row_with` find the cells of the `actions` and `selectable` columns. ActiveAdmin 4 writes no `data-column` on them, so these lookups used to fail.
- `BatchActions#apply` leaves an open menu open; clicking the toggle again closed it.
- A String `text:` together with a String `exact_text:` checks both, also in the case-insensitive cell and row matchers.
- `Flashes#flash_types`, a private method that a theme overrides to add the flash types it renders.
- `Comments` section for resource comments: `count`, `bodies`, `authors`, `has_comment?`, `add` and `delete`. The `form` selector leaves the comment form out.
- has_many support: `Form.has_many`, `Form#has_many` and the `HasMany` section with fieldsets, `add`, `remove` and `marked_for_destroy?`. `have_exact_fields` counts a has_many block as one declared element, so a form with an undeclared has_many block reports it as unexpected.
- Status tags: `Table::Row` and `AttributesTable` get `status_tag(key)`, `status_tags(key)`, `has_status_tag?(key, label = nil, status:)` and `has_no_status_tag?`. `type:` is an alias of `status:`.
- Sorting: `Table#sort_by(key, direction = nil)`, `#sort_direction`, `#has_sort?` (alias `sorted_by?`), `#has_no_sort?`, `#has_sortable_column?` and `#has_no_sortable_column?`.
- A panel nested in another panel is found by its own title; before, the outer panel matched too and Capybara raised `Ambiguous`.

- `Table::Row#has_cell?`, `Table#has_row?`, `AttributesTable#has_row?` and their `has_no_` forms ignore case for a String `text:` or `exact_text:`. Chrome reports text as CSS shows it, so a theme that uppercases a value no longer breaks the match.
- `StringFilter` and `NumericFilter` drive a filter whose key holds its predicate, such as `filter :uuid_eq`: ActiveAdmin renders a bare input without a predicate select.
- `Form::Field#required?`, `#input` (the field's first control) and `#force_fill(text)`, which sets a text control's value with JavaScript past its `maxlength`.
- `Table#row_with(key, text)`, `#has_row_with?` and `#has_no_row_with?` find a row by a cell's text, for tables without record ids.
- `MainMenu#href(*labels)`, and `has_item?` and `has_no_item?` take `href:`: a path, a full URL or a Regexp.
- `have_semantic_errors` and `have_no_semantic_errors` take a Regexp, which matches part of a message.
- `ActiveAdminPageObjects.register_field_class(wrapper_class, field_class)` and `.register_filter_class(wrapper_class, filter_class)`: a theme or plugin maps the formtastic class of its own input to its section class, and `form.field` and `filters.filter` return that class without a declaration. A registered class wins over the gem's class.
- Arguments that would make a matcher pass on any page raise `ArgumentError`: a record id that is not an Integer or a non-empty String in `Table#row`, `#has_row?` and `#has_no_row?`, an `only:` or `except:` scope that leaves no declared name, and a flash type of `nil`.
- `MainMenu#has_item?` and `#has_no_item?` wait, and take `wait:`.
- `DateRangeFilter#set` clears an end for `""` as for `nil`.
- `have_table` from `ActiveAdminPageObjects::RSpec::Matchers` calls the page object only when it defines `has_table?` itself, as `section :table` does; Capybara's own `has_table?` does not count.
- `Form::FileField` for formtastic's `file` input: `fill(path)` attaches the file, and `form.fill(attachment: path)` works. `Form#field` returns it by the input class.
- Disabled fields: `Form::Field#disabled?` and `#enabled?` on every field type, and `have_disabled_field(name)` and `have_enabled_field(name)` with their `have_no_` forms on a form.
- `Table#has_row?(record_id)` and `#has_no_row?(record_id)`: `expect(table).to have_row(customer.id)`.
- Regexp titles: `page.panel` and the `:active_admin_panel` selector take a Regexp for a title with a changing part, such as "Possible Routes (2)". A String still compares the whole title.
- `DownloadLinks`, declared with `section :download_links, ActiveAdminPageObjects::DownloadLinks`: `formats`, `have_format(format)`, `href(format)` and `click(format)` for the "Download: CSV XML JSON" links of an index page.
- Declared elements: `AttributesTable.row(key, label)`, `Table.column(key, label)`, `Filters.filter(name, label, type)` and `Form.field(name, label, type)` declare a section's elements with their labels, also inside a `section ... do` block. A filter or a field also needs its section class.
- `have_declared_rows`, `have_declared_columns`, `have_declared_filters` and `have_declared_fields` compare the declared labels with the page exactly. `have_exact_rows`, `have_exact_columns`, `have_exact_filters` and `have_exact_fields` also fail when the page has an element that is not declared. All take `only:` and `except:`. `declared_label_mismatches` and `exact_mismatches` return what differs.
- Lookups and matchers see only visible elements, as Capybara does by default. `visible: :all` on a call takes hidden elements too: `form.field(:notes, visible: :all)`, `have_exact_fields(visible: :all)`, `exact_mismatches(visible: :all)`. `visible: :all` on a declaration makes it the default for that element: `field :notes, "Notes", ActiveAdminPageObjects::Form::StringField, visible: :all`.
- Failure messages: with `ActiveAdminPageObjects::RSpec::Matchers` included, the `have_declared_*` and `have_exact_*` matchers and their `have_no_` forms list the missing elements, the unexpected elements and the labels that differ. `have_exact_field_errors` and `have_exact_semantic_errors` list the missing and the unexpected messages. `last_mismatches`, `last_field_errors` and `last_semantic_errors` return what the last of these matchers found.
- The untitled selection and actions columns of an index table are the columns `selectable` and `actions`, declared with the label `""`. ActiveAdmin 4 gives them no `data-column`.
- `Filters#filter` and `Form#field` return an instance of the declared class, and raise `ActiveAdminPageObjects::DeclaredClassMismatch`, a `Capybara::ExpectationNotMet`, unless it is the detected class or a subclass of it. `have_disabled_field` and `have_enabled_field` raise it too. To use your own field or filter class, declare it. A declaration defines no method on the section: reach it with `form.field(:name)` or `filters.filter(:name)`, and write your own methods in the section block for shortcuts.
- A section with declarations raises `ArgumentError` for an undeclared name before it queries the page.
- Typed form fields: `Form#field` returns `Form::StringField`, `SelectField`, `BooleanField`, `RadioField`, `CheckBoxesField` or `DatePickerField` by the formtastic input class. Each has a `fill(value)` for its type. `DatePickerField` is the `date_picker` input, a native `<input type="date">`. `form.fill(name: "Acme", active: false)` fills several fields in the given order.
- Form errors: `have_field_error`, `have_field_errors`, `have_exact_field_errors`, `have_semantic_errors` and `have_exact_semantic_errors(*messages, strict_order: false)`, each with its `have_no_` form.
- `Panel#links` lists the links of the body as `{ text:, href: }`, with the `href` attribute as the page wrote it.
- `ActiveAdminPageObjects::RSpec::Matchers`, loaded with `require "active_admin_page_objects/rspec"`: the matcher names of capybara_active_admin 1.0.0, which call the predicate of a page object and that gem's matcher for anything else.
- `MainMenu#labels(*parents)` lists the item labels at a menu level. `MainMenu#click(*labels)` opens each collapsed parent with its toggle button and clicks the item's link, as a user does; it sees visible items only, so a hidden submenu raises `Capybara::ElementNotFound`. `go` still visits the link's URL.
- Version 2.x: page objects for vanilla ActiveAdmin 4 only. The gem now depends on `activeadmin` (>= 4.0.0.beta23, < 5.0.0.a): the comments section needs the `active-admin-comments-form` id of beta20, and beta23 is the version the suite runs on. Vanilla ActiveAdmin 3 moves to the 1.x line.
- SitePrism page and sections for vanilla ActiveAdmin 4: layout, breadcrumbs, action items, flashes, main menu, index table, attributes table, panel, filters (string, numeric, select, boolean, date range), scopes, pagination, batch actions and formtastic forms.
- `ActiveAdminPageObjects.register_selectors(**map)` takes only the selector map. It can also replace a key ActiveAdmin 4 removed, such as `tabs`.
- `ActiveAdminPageObjects::Layout.add_section` and `Layout.add_element` add a section or an element to every page that includes `Layout`, including page classes defined earlier.
- `ActiveAdminPageObjects::SelectControl` drives a visible native `<select>` for `SelectFilter`, `BooleanFilter`, `Form::SelectField`, `Form::Field` and the predicate select of `StringFilter` and `NumericFilter`. A `<select>` that is hidden or marked `aria-hidden="true"`, as a JavaScript select widget leaves it, raises `Capybara::ElementNotFound` when it is picked from or read. A section class for a widget overrides the private `native_select_visibility` to return `:all` and read the hidden select, and overrides `select_option` or `fill` to drive the widget. A gem with a widget on every select prepends a module into `SelectControl`.
- `ActiveAdminPageObjects.check_version!` for theme and plugin page objects. Features ActiveAdmin 4 removed raise `RemovedInActiveAdmin4`.

### Removed

- `Table.default_header_names`. `have_header_names` and `have_no_header_names` need the names and raise `ArgumentError` without them. Declare the columns and use `have_declared_columns` instead.
