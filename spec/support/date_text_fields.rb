# frozen_string_literal: true

module DateTextFields
  # Turns the date and datetime-local inputs into text fields, as a theme with
  # ISO text date fields does: the value keeps its text, with a space for the
  # "T", and `data-date-text` keeps the input type. The `maxlength` that
  # ActiveAdmin sets goes, so that a spec sees all the text the gem types.
  # Needs a JavaScript driver.
  def show_dates_as_text
    page.execute_script(<<~JS)
      document.querySelectorAll("input[type=date], input[type=datetime-local]").forEach((input) => {
        const value = input.value.replace("T", " ")
        input.dataset.dateText = input.type
        input.type = "text"
        input.removeAttribute("maxlength")
        input.value = value
      })
    JS
  end

  # Runs the block with the selectors that such a theme registers.
  def with_date_text_selectors
    saved = ActiveAdminPageObjects::Selectors::MAP.dup
    ActiveAdminPageObjects.register_selectors(
      date_input: "input[type=date], input[data-date-text=date]",
      datetime_input: "input[type=datetime-local], input[data-date-text=datetime-local]"
    )
    yield
  ensure
    ActiveAdminPageObjects::Selectors::MAP.replace(saved)
  end
end

RSpec.configure { |config| config.include DateTextFields }
