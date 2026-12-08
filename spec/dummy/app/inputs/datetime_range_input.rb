# frozen_string_literal: true

# A filter as apps and plugins write their own: two datetime-local inputs
# whose names end in `_gteq_datetime` and `_lteq_datetime`.
class DatetimeRangeInput < ActiveAdmin::Inputs::Filters::DateRangeInput
  def to_html
    input_wrapping do
      fields = [gt_input_name, lt_input_name].map { |name| builder.datetime_field(name) }
      [label_html, '<div class="filters-form-input-group">', *fields, "</div>"].join("\n").html_safe
    end
  end

  def gt_input_name = "#{method}_gteq_datetime"
  def lt_input_name = "#{method}_lteq_datetime"
end
