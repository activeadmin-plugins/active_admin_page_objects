# frozen_string_literal: true

module ActiveAdminPageObjects
  # The flash messages under the page header. ActiveAdmin 4 renders the
  # `notice`, `alert` and `error` types only.
  class Flashes < Section
    selector_key :flashes

    TYPES = %i[notice alert error].freeze

    # True when a flash of +type+ contains +text+.
    # @raise [ArgumentError] when +type+ is not one of TYPES
    def has_flash?(type, text = nil, **options)
      has_css?(flash_selector(type), **given(text: text), **options)
    end

    # Waits until no flash of +type+ contains +text+.
    def has_no_flash?(type, text = nil, **options)
      has_no_css?(flash_selector(type), **given(text: text), **options)
    end

    # The flash texts, all of them or those of +type+.
    # @return [Array<String>]
    def messages(type = nil)
      selector = type ? flash_selector(type) : sel(:flash)
      all(selector).map { |el| el.text.strip }
    end

    # Checks +type+ without the page, for the checks that Layout runs.
    # @raise [ArgumentError] when this layout renders no flash of +type+
    def check_type!(type)
      return if type.respond_to?(:to_sym) && flash_types.include?(type.to_sym)

      raise ArgumentError, "flash type must be one of #{flash_types.inspect}, got #{type.inspect}"
    end

    private

    def flash_selector(type)
      check_type!(type)
      sel(:"flash_#{type}")
    end

    # The types this layout renders. A theme that renders more overrides it.
    def flash_types
      TYPES
    end
  end
end
