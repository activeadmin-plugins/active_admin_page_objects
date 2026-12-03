# frozen_string_literal: true

module ActiveAdminPageObjects
  # Text helpers shared by the sections.
  module Text
    # Collapses whitespace runs to one space and strips the ends.
    # @return [String]
    def squish(text)
      text.to_s.gsub(/[[:space:]]+/, " ").strip
    end

    # Squishes whitespace and case-folds, so "ID " matches "Id".
    # @return [String]
    def normalize_text(text)
      squish(text).downcase(:fold)
    end

    # True when both texts are equal after #normalize_text.
    def same_text?(actual, expected)
      normalize_text(actual) == normalize_text(expected)
    end

    # True when +actual+ matches +expected+: a Regexp matches the squished
    # text, anything else compares as #same_text?.
    def text_match?(actual, expected)
      expected.is_a?(Regexp) ? expected.match?(squish(actual)) : same_text?(actual, expected)
    end

    # Capybara options with a String `text:` or `exact_text:` turned into a
    # case-insensitive Regexp in `text:`; when both are set, the Regexp keeps
    # both. Chrome reports CSS-transformed text, so a tag uppercased by the
    # theme still matches "verified".
    # @return [Hash]
    def case_insensitive_text(options)
      text = options[:text]
      exact = options[:exact_text]
      return options if text.is_a?(Regexp) || !(text.is_a?(String) || exact.is_a?(String))

      pattern = if exact.is_a?(String)
                  text_pattern(exact, exact: true, containing: text)
                else
                  text_pattern(text, exact: exact == true)
                end
      options.except(:exact_text).merge(text: pattern)
    end

    # A Regexp matching +text+ with any whitespace between its words, ignoring
    # case. With +containing+, the match must also contain that text.
    # @return [Regexp]
    def text_pattern(text, exact: false, containing: nil)
      words = word_pattern(text)
      words = "\\A\\s*#{words}\\s*\\z" if exact
      return Regexp.new(words, Regexp::IGNORECASE) unless containing

      Regexp.new("(?=.*?#{word_pattern(containing)})#{words}", Regexp::IGNORECASE | Regexp::MULTILINE)
    end

    # The words of +text+, escaped and joined by `\\s+`.
    # @return [String]
    def word_pattern(text)
      text.to_s.split.map { |word| Regexp.escape(word) }.join("\\s+")
    end

    # The key formtastic writes into a field's id: a Symbol attribute such as
    # `:_memo` as it is, since formtastic keeps the leading underscore that
    # #slug strips; any other key as #slug gives it.
    # @return [String]
    def field_slug(key)
      text = key.to_s
      key.is_a?(Symbol) && text.match?(/\A[a-z0-9_]+\z/) ? text : slug(key)
    end

    # A date as the date inputs take it: "2026-01-31" for a Date or a Time,
    # and the text of anything else.
    # @return [String]
    def iso_date(value)
      value.respond_to?(:strftime) ? value.strftime("%Y-%m-%d") : value.to_s
    end

    # The key ActiveAdmin writes into `data-column` and `data-row`:
    # `"EXTERNAL ID"` and `:external_id` both become `"external_id"`.
    # @return [String]
    def slug(key)
      text = key.to_s
      return text.parameterize(separator: "_") if text.respond_to?(:parameterize)

      text.downcase.gsub(/[^a-z0-9]+/, "_").gsub(/\A_+|_+\z/, "")
    end
  end
end
