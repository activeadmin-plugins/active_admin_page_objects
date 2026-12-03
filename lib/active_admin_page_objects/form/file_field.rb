# frozen_string_literal: true

module ActiveAdminPageObjects
  class Form
    # A file field. `fill` attaches a file by its path, or several files to a
    # `multiple` input.
    class FileField < Field
      # Attaches the file at +paths+: a String or a Pathname, or an Array of
      # them for a `multiple` input. JavaScript drivers need absolute paths.
      # @raise [Capybara::FileNotFound] when a path has no file
      def fill(paths)
        # rack_test refuses an Array for an input without `multiple`.
        root_element.attach_file(paths.is_a?(Array) ? paths.map(&:to_s) : paths.to_s)
      end
    end
  end
end
