# frozen_string_literal: true

# A filter whose names end in `_gteq_datetime` and `_lteq_datetime`, which
# ActiveAdmin 4's own date_range does not render. `?with_datetime_filter=` is
# the type of its inputs, or `picker` for the names of active_admin_datetimepicker.
class DatetimeRangeInput < ActiveAdmin::Inputs::Filters::DateRangeInput
  def to_html
    input_wrapping do
      fields = [gt_input_name, lt_input_name].map { |name| builder.public_send(field_helper, name) }
      [label_html, '<div class="filters-form-input-group">', *fields, "</div>"].join("\n").html_safe
    end
  end

  def gt_input_name = "#{method}_gteq_datetime#{'_picker' if picker?}"
  def lt_input_name = "#{method}_lteq_datetime#{'_picker' if picker?}"

  private

  def mode = template.params[:with_datetime_filter]
  def picker? = mode == "picker"
  def field_helper = mode == "date" ? :date_field : :datetime_field
end
