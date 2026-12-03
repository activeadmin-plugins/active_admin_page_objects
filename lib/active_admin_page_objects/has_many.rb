# frozen_string_literal: true

module ActiveAdminPageObjects
  # A `has_many` block of a resource form, with the fieldsets of its nested
  # records. Reached with `form.has_many(:line_items)`.
  class HasMany < Section
    selector_key :has_many

    class << self
      # Sets the section class of the fieldsets. A has_many declared on a form
      # sets the class built from its block.
      attr_writer :fieldset_class

      # The section class of the fieldsets.
      # @return [Class]
      def fieldset_class
        @fieldset_class || (superclass.respond_to?(:fieldset_class) ? superclass.fieldset_class : Fieldset)
      end
    end

    # One nested record's fieldset. Fields are named and typed like the
    # form's: see Fields. A has_many block nested in the fieldset is not one
    # of its fields.
    class Fieldset < Section
      include SelectControl
      include Fields

      # Removes a new, unsaved fieldset, or ticks the delete checkbox of a saved one.
      # @raise [ArgumentError] when the fieldset has neither
      def remove
        if has_css?(sel(:has_many_remove), wait: false)
          find(:active_admin, :has_many_remove).click
        elsif has_css?(sel(:has_many_delete), wait: false)
          find(:active_admin, :has_many_delete).check
        else
          raise ArgumentError, "the fieldset has no remove link and no delete checkbox"
        end
      end

      # True when the fieldset has what #remove uses: the remove link of a
      # new record or the delete checkbox of a saved one.
      def has_remove?(**options)
        has_css?(remove_selector, **options)
      end

      # Waits until the fieldset has neither, as for a saved record of a
      # has_many without `allow_destroy`.
      def has_no_remove?(**options)
        has_no_css?(remove_selector, **options)
      end

      # True when the delete checkbox of a saved record is ticked.
      def marked_for_destroy?
        has_css?(sel(:has_many_delete), wait: false) && find(:active_admin, :has_many_delete).checked?
      end

      private

      def remove_selector
        "#{sel(:has_many_remove)}, #{sel(:has_many_delete)}"
      end

      # Formtastic ids a field `<name with [] turned into _>`, so the prefix of
      # `order[line_items_attributes][0][sku]` is `order_line_items_attributes_0`.
      # A check_boxes or multiple select name ends in `[]` after the attribute.
      def field_prefix
        first_control_name.delete_suffix("[]").sub(/\[[^\]]*\]\z/, "").tr("[", "_").delete("]")
      end
    end

    # The block heading.
    # @return [String]
    def heading
      find(:css, sel(:has_many_heading), match: :first).text.strip
    end

    # The number of fieldsets.
    # @return [Integer]
    def count
      all(:active_admin, :has_many_fieldset, wait: false).size
    end

    # All fieldsets, in page order.
    # @return [Array<Fieldset>]
    def fieldsets
      all(:active_admin, :has_many_fieldset, wait: false).map { |node| self.class.fieldset_class.new(self, node) }
    end

    # The fieldset at +index+ (0-based), or the one with a field labelled
    # +label+, waiting for it to appear. A has_many that labels each record's
    # input with the record's name is reached by that name: `fieldset(label:
    # "Kyiv")`. The label is compared ignoring case and the required "*"; a
    # Regexp matches part of it.
    # @raise [ArgumentError] unless exactly one of +index+ and +label+ is given
    # @return [Fieldset]
    def fieldset(index = nil, label: nil)
      raise ArgumentError, "give a fieldset index or label:, not both" if index.nil? == label.nil?

      node = index ? all(:active_admin, :has_many_fieldset, minimum: index + 1)[index] : labelled_fieldset(label)
      self.class.fieldset_class.new(self, node)
    end

    # True when a fieldset has a field labelled +label+.
    def has_fieldset?(label:, **options)
      eventually(**options) { find_labelled_fieldset(label) }
    end

    # Waits until no fieldset has a field labelled +label+.
    def has_no_fieldset?(label:, **options)
      eventually(**options) { find_labelled_fieldset(label).nil? }
    end

    # Clicks the add link, waits for the new fieldset and returns it.
    # @return [Fieldset]
    def add
      before = count
      find(:active_admin, :has_many_add).click
      fieldset(before)
    end

    # Removes the fieldset at +index+: a new one with its remove link, a saved
    # one by ticking its delete checkbox.
    # @raise [ArgumentError] when the fieldset has neither
    def remove(index)
      fieldset(index).remove
    end

    # True when there are +count+ fieldsets, or any when +count+ is nil.
    def has_fieldsets?(count: nil, **options)
      has_css?(sel(:has_many_fieldset), **given(count: count), **options)
    end

    # Waits until there are no fieldsets, or not +count+ fieldsets.
    def has_no_fieldsets?(count: nil, **options)
      has_no_css?(sel(:has_many_fieldset), **given(count: count), **options)
    end

    private

    def labelled_fieldset(label)
      root_element.synchronize do
        find_labelled_fieldset(label) ||
          raise(Capybara::ElementNotFound, "no fieldset with a field labelled #{label.inspect}")
      end
    end

    # The container's own fieldsets, and their own field labels (a radio
    # group's too), so a nested has_many or a check box choice never matches.
    # Rails' field_error_proc wraps the label of a field with an error in
    # `div.field_with_errors`.
    OWN_FIELDSETS_XPATH = "./fieldset[contains(concat(' ', normalize-space(@class), ' '), ' has-many-fields ')]"
    OWN_LABELS_XPATH = "./ol/li/label | ./ol/li/div/label | ./ol/li/fieldset/legend/label"
    private_constant :OWN_FIELDSETS_XPATH, :OWN_LABELS_XPATH

    def find_labelled_fieldset(label)
      all(:xpath, OWN_FIELDSETS_XPATH, wait: false).find do |node|
        node.all(:xpath, OWN_LABELS_XPATH, wait: false).any? { |field_label| text_match?(label_text(field_label), label) }
      end
    end

    # The label text without formtastic's required marker, `<abbr title="required">*</abbr>`.
    def label_text(field_label)
      text = squish(field_label.text)
      marker = field_label.first(:css, sel(:form_required_marker_abbr), minimum: 0, wait: false)
      marker ? text.delete_suffix(squish(marker.text)).strip : text
    end
  end
end
