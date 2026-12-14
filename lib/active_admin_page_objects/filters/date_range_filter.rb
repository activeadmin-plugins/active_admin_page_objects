# frozen_string_literal: true

require "date"

module ActiveAdminPageObjects
  # A date range filter: "from" and "to" inputs. A datetime input takes the
  # date and the time to the minute, a date input the date.
  class DateRangeFilter < Filter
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

    def fill_date(input, value)
      input.set(input_text(input, value.is_a?(String) ? parse_date(value) : value))
    end

    def range_matches?(from, to)
      holds?(from_input, from) && holds?(to_input, to)
    end

    # Rails renders a datetime-local value with seconds, and a browser drops
    # zero seconds, so both sides are compared to the minute. Text that is no
    # ISO date, such as a typed "2026-02-30", compares as it is.
    def holds?(input, value)
      input_text(input, readable_date(input.value.to_s)) == input_text(input, readable_date(value))
    end

    def readable_date(value)
      value.is_a?(String) ? parse_date(value) : value
    rescue Date::Error
      value
    end

    # A date and time field shown as text takes "2026-01-31 10:30".
    def parse_date(text)
      text = text.strip
      return text if text == ""

      text.match?(/\d[Tt ]\d/) ? DateTime.iso8601(text.sub(" ", "T")) : Date.iso8601(text)
    end

    def input_text(input, value)
      value.to_s.empty? ? "" : date_text(input, value)
    end
  end
end
