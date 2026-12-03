# frozen_string_literal: true

module ActiveAdminPageObjects
  class Form
    # A select field. `fill` picks an option by its text. A subclass for a JS
    # select widget overrides `native_select_visibility`.
    class SelectField < Field
      # Picks the option labelled +label+. +search+ is the text a select
      # widget types to find it; the native <select> ignores it.
      def fill(label, search: nil)
        choose_option(root_element, label.to_s, **{ search: search }.compact)
      end

      # The option texts, without the blank option.
      # @return [Array<String>]
      def options
        option_texts(option_nodes)
      end

      # The text of the selected option, or nil when the blank option is
      # selected. A multiple select: the first one; see #selected_options.
      # @return [String, nil]
      def selected
        selected_options.first
      end

      # The texts of the selected options, for a multiple select.
      # @return [Array<String>]
      def selected_options
        option_texts(option_nodes.select(&:selected?))
      end

      # True when exactly +labels+ are selected, in any order: one label for a
      # single select, several for a multiple select.
      # @raise [ArgumentError] when no labels are given
      def has_selected?(*labels)
        selected_option?(root_element, selection(labels))
      end

      # Waits until the selected options are no longer +labels+.
      # @raise [ArgumentError] when no labels are given
      def has_no_selected?(*labels)
        not_selected_option?(root_element, selection(labels))
      end

      private

      def selection(labels)
        raise ArgumentError, "no option labels given" if labels.empty?

        labels.size == 1 ? labels.first : labels
      end

      def option_nodes
        native_select(root_element).all("option", visible: :all, wait: false)
      end

      def option_texts(nodes)
        nodes.map { |option| option.text(:all).strip }.reject(&:empty?)
      end
    end
  end
end
