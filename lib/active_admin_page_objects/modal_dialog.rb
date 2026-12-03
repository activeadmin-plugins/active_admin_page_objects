# frozen_string_literal: true

module ActiveAdminPageObjects
  # The modal dialog ActiveAdmin opens for batch actions that ask to confirm or
  # for input. Needs a JavaScript driver. Reached with `page.modal_dialog`.
  class ModalDialog < Section
    include SelectControl

    selector_key :modal_dialog

    # The dialog title text.
    # @return [String]
    def title
      find(:active_admin, :modal_dialog_title).text.strip
    end

    # Sets the field named +name+: types into an input, picks the option
    # labelled +with+ in a select, or types a date (a Date or an ISO string)
    # into a datepicker input. A select goes through SelectControl, so a
    # select widget module drives it here too.
    def fill(name, with:)
      field = find(:active_admin, :modal_dialog_form).find(:css, field_selector(name))
      if field.tag_name == "select"
        choose_option(field.find(:xpath, ".."), with.to_s)
      elsif class_names(field).include?("datepicker")
        type_date(field, iso_date(with))
      else
        field.set(with)
      end
    end

    # Waits for OK to be enabled, clicks it and waits until the dialog is gone.
    def confirm
      click_enabled(:modal_dialog_ok)
      wait_until_gone
    end

    # Waits for Cancel to be enabled, clicks it and waits until the dialog is gone.
    def cancel
      click_enabled(:modal_dialog_cancel)
      wait_until_gone
    end

    # True when the dialog form has a field named +name+. Takes the filters of
    # Capybara's `:field` selector: `with:`, `type:`, `disabled:`, `placeholder:`.
    def has_field?(name, **options)
      dialog_form.has_selector?(:field, name: name.to_s, **options)
    end

    # Waits until the dialog form has no such field.
    def has_no_field?(name, **options)
      dialog_form.has_no_selector?(:field, name: name.to_s, **options)
    end

    private

    def dialog_form
      find(:active_admin, :modal_dialog_form)
    end

    # An app may keep a button disabled until the dialog loads its content.
    def click_enabled(key)
      find(:css, "#{sel(key)}:not(:disabled)").click
    end

    def field_selector(name)
      format('[name="%s"]', name)
    end

    # The root element is stale once the dialog closes, so ask the session.
    def wait_until_gone
      root_element.session.assert_no_selector(:css, sel(:modal_dialog))
    end
  end
end
