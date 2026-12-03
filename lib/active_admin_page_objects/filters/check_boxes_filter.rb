# frozen_string_literal: true

module ActiveAdminPageObjects
  # A check_boxes filter (`filter :tier, as: :check_boxes`): one checkbox per
  # choice, found by its label.
  class CheckBoxesFilter < Filter
    # Ticks the checkboxes labelled +labels+ and unticks the others.
    def set(labels)
      labels = Array(labels).map(&:to_s)
      uncheck(*(checked - labels))
      check(*labels)
    end

    # Ticks the checkboxes labelled +labels+.
    def check(*labels)
      labels.each { |label| choice(label).set(true) }
    end

    # Unticks the checkboxes labelled +labels+.
    def uncheck(*labels)
      labels.each { |label| choice(label).set(false) }
    end

    # The choice labels, in page order.
    # @return [Array<String>]
    def options
      choices.map(&:first)
    end

    # The labels of the ticked checkboxes.
    # @return [Array<String>]
    def checked
      choices.select { |_label, input| input.checked? }.map(&:first)
    end

    # True when exactly +labels+ are ticked, in any order. No labels: none ticked.
    def has_checked?(*labels, **options)
      eventually(**options) { checked_labels_match?(labels) }
    end

    # Waits until the ticked checkboxes are no longer exactly +labels+.
    def has_no_checked?(*labels, **options)
      eventually(**options) { !checked_labels_match?(labels) }
    end

    private

    def choices
      all(:active_admin, :filter_choice, wait: false).map do |label|
        [label.text(:all).strip, label.find("input", visible: :all)]
      end
    end

    def choice(label)
      choices.find { |text, _input| same_text?(text, label) }&.last ||
        raise(Capybara::ElementNotFound, "no choice #{label.inspect} in #{options.inspect}")
    end

    def checked_labels_match?(labels)
      checked.map { |label| normalize_text(label) }.sort == labels.map { |label| normalize_text(label) }.sort
    end
  end
end
