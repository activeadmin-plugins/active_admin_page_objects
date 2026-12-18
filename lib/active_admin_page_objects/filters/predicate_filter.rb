# frozen_string_literal: true

module ActiveAdminPageObjects
  # A filter with a predicate select and one value input (string, numeric).
  # Changing the predicate renames the input in JavaScript, so a predicate
  # other than the current one needs a JavaScript driver. A hidden predicate
  # select is not found: see SelectControl. A filter whose key holds its
  # predicate (`filter :uuid_eq`) has a bare input and no predicate select.
  class PredicateFilter < Filter
    include SelectControl

    # Picks +predicate+ and types +with+. The predicate is the option label
    # ("Equals") or the ransack suffix (`:eq`); nil keeps the current one.
    def fill_in(with:, predicate: nil)
      choose_option(predicate_scope, predicate_label(predicate)) if predicate
      value_input.set(with.to_s)
    end

    # True when the input holds +value+ and +predicate+ is selected.
    def has_value?(value, predicate: nil, **options)
      eventually(**options) { value_matches?(value, predicate) }
    end

    # Waits until the input no longer holds +value+ with +predicate+.
    def has_no_value?(value, predicate: nil, **options)
      eventually(**options) { !value_matches?(value, predicate) }
    end

    # The selected predicate label, or nil without a visible predicate select.
    # @return [String, nil]
    def predicate
      select = predicate_select
      select && selected_label(select)
    end

    # The predicate labels that the select offers, in order; [] without a
    # visible predicate select.
    # @return [Array<String>]
    def predicates
      select = predicate_select
      select ? select.all("option", visible: :all).map { |option| option.text(:all).strip } : []
    end

    # True when the select offers exactly +labels+, in order, ignoring case.
    def has_predicates?(*labels, **options)
      eventually(**options) { texts_match?(predicates, labels) }
    end

    # Waits until the select no longer offers exactly +labels+.
    def has_no_predicates?(*labels, **options)
      eventually(**options) { !texts_match?(predicates, labels) }
    end

    private

    # ActiveAdmin renders a filter whose key holds the predicate as a bare
    # input in the wrapper, outside the input group.
    def value_input
      root_element.synchronize do
        first(:active_admin, :filter_value, minimum: 0, wait: false) ||
          first(:xpath, "./input", minimum: 0, wait: false) ||
          raise(Capybara::ElementNotFound, "#{self.class} has no value input")
      end
    end

    def predicate_select
      first(:active_admin, :filter_predicate, minimum: 0, **native_select_lookup) { |select| native_select_shown?(select) }
    end

    def predicate_select!
      predicate_select || raise(Capybara::ElementNotFound, "#{self.class} has no predicate select")
    end

    def predicate_scope
      predicate_select!.find(:xpath, "..")
    end

    def selected_label(select)
      option_text(select, select.value)
    end

    def predicate_label(predicate)
      return predicate unless predicate.is_a?(Symbol)

      option = predicate_scope.first(predicate_option_css(predicate), visible: :all, minimum: 0)
      option ? option.text(:all).strip : raise(ArgumentError, "no #{predicate.inspect} predicate in #{self.class}")
    end

    # ActiveAdmin writes the option values `<attribute>_<predicate>`. The whole
    # value keeps `:eq` from taking `name_not_eq`; a wrapper without the
    # `q_<attribute>_input` id is matched by the suffix.
    def predicate_option_css(predicate)
      attribute = root_element[:id].to_s[/\Aq_(.+)_input\z/, 1]
      attribute ? %(option[value="#{attribute}_#{predicate}"]) : %(option[value$="_#{predicate}"])
    end

    def value_matches?(value, predicate)
      selected = selected_label(predicate_select!) if predicate
      return false unless value_input.value.to_s == value.to_s

      predicate.nil? || same_text?(selected, predicate_label(predicate))
    end
  end
end
