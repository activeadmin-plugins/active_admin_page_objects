# frozen_string_literal: true

require_relative "string_field"

module ActiveAdminPageObjects
  class Form
    # An `as: :date_picker` field: a native `<input type="date">`.
    class DatePickerField < StringField
      # Sets the date: a Date, a Time, or a string such as "2026-01-31".
      def fill(value)
        set_text(input, value.to_s.empty? ? "" : value)
      end
    end
  end
end
