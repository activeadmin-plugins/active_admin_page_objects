# frozen_string_literal: true

require "date"

module ActiveAdminPageObjects
  # A date range filter: "from" and "to" inputs. A `datetime-local` input
  # takes the date and the time to the minute, any other input the date.
  class DateRangeFilter < Filter
    DATETIME_LOCAL = "%Y-%m-%dT%H:%M"
    private_constant :DATETIME_LOCAL

    # Sets the range. Takes Date and Time objects or ISO strings
    # ("2026-01-31", "2026-01-31T10:30"); nil or "" clears that end.
    # @raise [Date::Error] for a string that is not an ISO date
    def set(from, to = nil)
      fill_date(from_input, from)
      fill_date(to_input, to)
    end

    # True when the inputs hold +from+ and +to+.
    def has_range?(from, to = nil, **options)
      eventually(**options) { range_matches?(from, to) }
    end

    # Waits until the inputs no longer hold +from+ and +to+.
    def has_no_range?(from, to = nil, **options)
      eventually(**options) { !range_matches?(from, to) }
    end

    private

    def from_input
      find(:active_admin, :filter_range_from)
    end

    def to_input
      find(:active_admin, :filter_range_to)
    end

    # rack_test writes a Time as its `to_s`, so the inputs get formatted text.
    def fill_date(input, value)
      value = DateTime.iso8601(value) if value.is_a?(String) && value != ""
      input.set(input_text(input, value))
    end

    def range_matches?(from, to)
      holds?(from_input, from) && holds?(to_input, to)
    end

    # Rails renders a datetime-local value with seconds, and a browser drops
    # zero seconds, so both sides are compared to the minute.
    def holds?(input, value)
      input_text(input, input.value.to_s) == input_text(input, value)
    end

    def input_text(input, value)
      return iso_date(value) if value.to_s.empty? || input[:type] != "datetime-local"

      value = DateTime.iso8601(value) if value.is_a?(String)
      value.strftime(DATETIME_LOCAL)
    end
  end
end
