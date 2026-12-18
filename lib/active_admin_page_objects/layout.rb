# frozen_string_literal: true

module ActiveAdminPageObjects
  # Include into a SitePrism::Page for pages rendered in the ActiveAdmin
  # layout. Each element and section also gets SitePrism's `has_<name>?` and
  # `has_no_<name>?` predicates.
  module Layout
    # Element name => selector-map key.
    ELEMENTS = {
      site_title: :site_title,
      dark_mode_toggle: :dark_mode_toggle,
      theme_switcher: :dark_mode_toggle,
      user_menu_button: :user_menu_button,
      page_title: :page_title,
      blank_slate: :blank_slate
    }.freeze

    class << self
      # Registered elements: name => find arguments.
      # @return [Hash{Symbol => Array}]
      def elements
        @elements ||= ELEMENTS.to_h { |name, key| [name, [:active_admin, key]] }
      end

      # Registered sections: name => [section class, *find arguments].
      # @return [Hash{Symbol => Array}]
      def sections
        @sections ||= {
          breadcrumbs: [Breadcrumbs],
          action_items: [ActionItems],
          flashes: [Flashes],
          main_menu: [MainMenu]
        }
      end

      # The classes that included Layout.
      # @return [Array<Class>]
      def includers
        @includers ||= []
      end

      def included(base)
        includers << base
        elements.each { |name, args| base.element(name, *args) }
        sections.each { |name, (klass, *args)| base.section(name, klass, *args) }
      end

      # Registers an element and declares it on every page that included
      # Layout, including ones defined before the call. Re-adding a name
      # replaces it.
      def add_element(name, *find_args)
        elements[name] = find_args
        includers.each { |base| base.element(name, *find_args) }
      end

      # Registers a section and declares it on every page that included
      # Layout, including ones defined before the call. Re-adding a name
      # replaces it. For example:
      #   ActiveAdminPageObjects::Layout.add_section(:tabs_bar, MyTheme::TabsBar)
      def add_section(name, klass, *find_args)
        sections[name] = [klass, *find_args]
        includers.each { |base| base.section(name, klass, *find_args) }
      end
    end

    # The panel titled +title+: a String (case-insensitive) or a Regexp.
    # @return [Panel]
    def panel(title)
      Panel.new(self, find(:active_admin_panel, title))
    end

    # True when a panel titled +title+ is shown: a String (case-insensitive)
    # or a Regexp. Takes Capybara's options, such as `wait:` and `count:`.
    def has_panel?(title, **options)
      has_selector?(:active_admin_panel, title, **options)
    end

    # Waits until no panel titled +title+ is shown.
    def has_no_panel?(title, **options)
      has_no_selector?(:active_admin_panel, title, **options)
    end

    # The utility navigation of ActiveAdmin 3.
    # @raise [RemovedInActiveAdmin4] on ActiveAdmin 4
    def utility_navigation
      find(:active_admin, :utility_navigation)
    end

    # True when an action item labelled +label+ (case-insensitive) is shown.
    # Unlike `action_items.has_item?`, a page without the action items
    # container, such as a custom page without one, has no item.
    def has_action_item?(label, **options)
      action_item_shown?(label, true, **options)
    end

    # Waits until no action item labelled +label+ is shown. Passes on a page
    # without the action items container.
    def has_no_action_item?(label, **options)
      action_item_shown?(label, false, **options)
    end

    # True when a flash of +type+ contains +text+. Unlike `flashes.has_flash?`,
    # a page without the flash container, which ActiveAdmin renders only with a
    # flash, has no flash.
    # @raise [ArgumentError] when the layout renders no flash of +type+
    def has_flash?(type, text = nil, **options)
      flash_shown?(type, text, true, **options)
    end

    # Waits until no flash of +type+ contains +text+. Passes on a page without
    # the flash container.
    # @raise [ArgumentError] when the layout renders no flash of +type+
    def has_no_flash?(type, text = nil, **options)
      flash_shown?(type, text, false, **options)
    end

    private

    def action_item_shown?(label, expected, **options)
      layout_eventually(**options) do
        action_item_labels.any? { |text| ActiveAdminPageObjects.same_text?(text, label) } == expected
      end
    end

    def flash_shown?(type, text, expected, wait: Capybara.default_max_wait_time, **options)
      flashes_class = Layout.sections.fetch(:flashes).first
      flashes_class.new(self, nil).check_type!(type)
      layout_eventually(wait: wait) do
        container = page.first(:active_admin, :flashes, minimum: 0, wait: false)
        shown = !container.nil? && flashes_class.new(self, container).has_flash?(type, text, wait: false, **options)
        shown == expected
      end
    end

    # Retries the block on the whole page until it is true or the wait time runs out.
    def layout_eventually(wait: Capybara.default_max_wait_time)
      page.document.synchronize(wait == false ? 0 : wait) do
        yield || raise(Capybara::ExpectationNotMet)
      end
      true
    rescue Capybara::ExpectationNotMet
      false
    end

    def action_item_labels
      container = page.first(:active_admin, :action_items, minimum: 0, wait: false)
      container ? ActionItems.new(self, container).labels : []
    end
  end
end
