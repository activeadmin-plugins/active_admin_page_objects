# frozen_string_literal: true

module ActiveAdminPageObjects
  # The attributes table of a show page. Rows are keyed by the `row :foo`
  # symbol, or by the label parameterized with `_`. Declare the rows and
  # their labels on the section:
  #
  #   section :attributes_table, ActiveAdminPageObjects::AttributesTable do
  #     row :name, "Name"
  #     row :external_id, "External ID"
  #   end
  class AttributesTable < Section
    include Declarations

    selector_key :attributes_table

    class << self
      # Declares row +key+ with the +label+ of its header cell. +visible+ is
      # the Capybara option the row is found with.
      def row(key, label, visible: nil)
        declare(key, label, visible: visible)
      end
    end

    # True when row +key+ has a value cell matching the Capybara options. A
    # String `text:` or `exact_text:` ignores case.
    def has_row?(key, **options)
      has_css?(cell_selector(key), **visibility_of(key), **case_insensitive_text(options))
    end

    # Waits until row +key+ has no value cell matching the Capybara options.
    def has_no_row?(key, **options)
      has_no_css?(cell_selector(key), **visibility_of(key), **case_insensitive_text(options))
    end

    # The `<tr>` of row +key+. A hidden row is found with `visible: :all`.
    # @return [Capybara::Node::Element]
    def row(key, visible: nil)
      find(:css, row_selector(key), **visibility_of(key, visible))
    end

    # The value text of row +key+: the DOM text when the lookup takes hidden rows.
    # @return [String]
    def value(key, visible: nil)
      visibility = visibility_of(key, visible)
      text_of(find(:css, cell_selector(key), **visibility), visibility).strip
    end

    # The row keys in page order, as `data-row` writes them: ["id", "uuid"].
    # A row without a title has no key and is left out.
    # @return [Array<String>]
    def row_keys(visible: nil)
      page_element_keys(**given(visible: visible))
    end

    # True when row +key+ shows ActiveAdmin's empty marker for a blank value.
    # Does not wait. A hidden row is found with `visible: :all`.
    # @raise [Capybara::ElementNotFound] when there is no such row
    def empty?(key, visible: nil)
      visibility = visibility_of(key, visible)
      empty_marker_in?(find(:css, cell_selector(key), wait: false, **visibility), visibility)
    end

    # True when row +key+ shows the empty marker. Takes `visible:` and `wait:`.
    def has_empty_row?(key, visible: nil, **options)
      visibility = visibility_of(key, visible)
      eventually(**options) { empty_row?(key, visibility) }
    end

    # Waits until row +key+ shows no empty marker, or is gone.
    def has_no_empty_row?(key, visible: nil, **options)
      visibility = visibility_of(key, visible)
      eventually(**options) { !empty_row?(key, visibility) }
    end

    # `has_declared_rows?`, `has_exact_rows?` and their `has_no_` forms.
    Declarations.define_predicates(self, :rows)

    private

    def empty_row?(key, visibility)
      cell = first(:css, cell_selector(key), minimum: 0, wait: false, **visibility)
      !cell.nil? && empty_marker_in?(cell, visibility)
    end

    # Looks inside the cell, so a theme's marker selector with a comma stays
    # scoped to the row.
    def empty_marker_in?(cell, visibility)
      cell.has_css?(sel(:attributes_table_empty_value), wait: false, **visibility)
    end

    def row_selector(key)
      declaration_for(key)
      sel(:attributes_table_row, slug(key))
    end

    def cell_selector(key)
      "#{row_selector(key)} > td"
    end

    def declared_label_text(key, _declaration, **visibility)
      label_text("#{sel(:attributes_table_row, key)} > th", **visibility)
    end

    # A row without a title has no `data-row` and no key.
    def page_element_keys(**visibility)
      all(:css, sel(:attributes_table_rows), wait: false, **visibility).map { |row| row[:"data-row"].to_s }
    end
  end
end
