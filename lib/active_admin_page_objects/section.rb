# frozen_string_literal: true

module ActiveAdminPageObjects
  # Base class for the gem's sections. Subclass it, or any section, to extend.
  class Section < SitePrism::Section
    include Text

    private(*Text.instance_methods)

    class << self
      # Sets the default locator to the selector-map entry +key+, resolved
      # when the section is found.
      def selector_key(key)
        set_default_search_arguments :active_admin, key
      end
    end

    private

    def sel(key, *args)
      ActiveAdminPageObjects.selector(key, *args)
    end

    # The options that are set. Capybara reads `count: nil` and `text: nil`
    # as values to match, so an unset option is left out.
    def given(**options)
      options.compact
    end

    def class_names(node)
      node[:class].to_s.split
    end

    # True when +actual+ holds the +expected+ texts, in order, ignoring case.
    def texts_match?(actual, expected)
      actual.size == expected.size && actual.zip(expected).all? { |a, e| same_text?(a, e) }
    end

    # JavaScript drivers return the resolved `href` property; the attribute is what the page wrote.
    def href_attribute(link)
      link.session.evaluate_script("arguments[0].getAttribute('href')", link).to_s
    rescue Capybara::NotSupportedByDriverError
      link[:href].to_s
    end

    # Sets +input+ to +value+; a Date or Time goes in as #date_text.
    def set_text(input, value)
      input.set(value.respond_to?(:strftime) ? date_text(input, value) : value)
    end

    # The ISO text +input+ takes for a Date or Time +value+: the date for a
    # date input, the date and the time to the minute for a datetime input,
    # with a "T" in a native `datetime-local` one. Any other input takes the
    # date, and the time too when +value+ has one. rack_test writes a Time
    # as its `to_s`, which no date input takes.
    # @return [String]
    def date_text(input, value)
      return value.to_s unless value.respond_to?(:strftime)
      return value.strftime("%Y-%m-%dT%H:%M") if input[:type] == "datetime-local"
      return value.strftime("%Y-%m-%d") if input[:type] == "date" || input.matches_css?(sel(:date_input), wait: false)

      with_time = value.respond_to?(:hour) || input.matches_css?(sel(:datetime_input), wait: false)
      value.strftime(with_time ? "%Y-%m-%d %H:%M" : "%Y-%m-%d")
    end

    # Retries the block until it is truthy or the wait time runs out.
    # Capybara's synchronize takes `false` as a number, so it becomes 0 here.
    def eventually(wait: Capybara.default_max_wait_time)
      root_element.synchronize(wait == false ? 0 : wait) do
        yield || raise(Capybara::ExpectationNotMet)
      end
      true
    rescue Capybara::ExpectationNotMet
      false
    end
  end
end
