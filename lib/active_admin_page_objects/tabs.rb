# frozen_string_literal: true

module ActiveAdminPageObjects
  # The `tabs` component. jQuery UI switches the tabs, so #current and #switch
  # need a JavaScript driver; without one every tab body is shown, and
  # `body(label)` reads a tab's body. A tab is
  # named by its whole label, ignoring case, or by a Regexp for a label with a
  # changing part: `switch(/\AOrders \(\d+\)\z/)`.
  class Tabs < Section
    selector_key :tabs

    # The tab labels in document order.
    # @return [Array<String>]
    def labels
      links.map { |link| link.text.strip }
    end

    # The label of the open tab, or nil before jQuery UI has set the tabs up.
    # @return [String, nil]
    def current
      current_link&.text&.strip
    end

    # Opens the tab labelled +label+: a String (case-insensitive) or a Regexp.
    def switch(label)
      tab_link(label).click
    end

    # The body of the tab labelled +label+, or else of the open tab, or else of
    # the first tab. A JavaScript driver shows the open tab's body only, so
    # #switch to a tab before reading it there.
    # @raise [Capybara::ElementNotFound] when there is no tab labelled +label+
    # @return [Capybara::Node::Element]
    def body(label = nil)
      link = label.nil? ? current_link : tab_link(label)
      fragment = link && link[:href].to_s[/#(.+)\z/, 1]
      fragment ? find(:id, fragment) : find(:active_admin, :tab_panel, match: :first)
    end

    # True when there is a tab labelled +label+.
    def has_tab?(label, **options)
      eventually(**options) { find_link(label) }
    end

    # Waits until there is no tab labelled +label+.
    def has_no_tab?(label, **options)
      eventually(**options) { find_link(label).nil? }
    end

    private

    def links
      all(:active_admin, :tab_link)
    end

    def current_link
      first(:active_admin, :tab_current_link, minimum: 0, wait: false)
    end

    def tab_link(label)
      find_link(label) || raise(Capybara::ElementNotFound, "no tab #{label.inspect} in #{labels.inspect}")
    end

    def find_link(label)
      links.find { |link| text_match?(link.text, label) }
    end
  end
end
