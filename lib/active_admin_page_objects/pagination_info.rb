# frozen_string_literal: true

module ActiveAdminPageObjects
  # The line above an index table's pagination, such as "Showing 1-5 of 12".
  # ActiveAdmin renders it on a single page too, where it has no pagination
  # links: "Showing all 2". Declare it on the page:
  #
  #   section :pagination_info, ActiveAdminPageObjects::PaginationInfo
  #
  # The numbers come from the bold parts of the line, so a translated line
  # reads the same.
  class PaginationInfo < Section
    selector_key :pagination_info

    RANGE = /\A(\d+)\s*-\s*(\d+)\z/
    COUNT = /\A(?:\D*\s)?(\d+)\z/
    private_constant :RANGE, :COUNT

    # The line as the page shows it, such as "Showing 1-5 of 12".
    # @return [String]
    def text
      squish(root_element.text)
    end

    # The rows shown: 1..5 for "Showing 1-5 of 12", 1..2 for "Showing all 2",
    # or nil for an empty collection.
    # @return [Range, nil]
    def range
      first = bold_texts.first
      case first
      when nil then nil
      when RANGE then Integer(first[RANGE, 1])..Integer(first[RANGE, 2])
      when /\A\d+\z/ then Integer(first)..Integer(first)
      when COUNT then 1..Integer(first[COUNT, 1]) # "all 2"
      end
    end

    # The number of records: 12 for "Showing 1-5 of 12", 2 for "Showing all 2",
    # 0 for an empty collection, or nil when the index hides the total
    # (`pagination_total: false`).
    # @return [Integer, nil]
    def total
      texts = bold_texts
      return 0 if texts.empty?

      count = texts.last[COUNT, 1]
      count && Integer(count)
    end

    # True when the line shows +count+ records in total.
    def has_total?(count, **options)
      eventually(**options) { total == count }
    end

    # Waits until the line no longer shows +count+ records in total.
    def has_no_total?(count, **options)
      eventually(**options) { total != count }
    end

    private

    def bold_texts
      all("b", wait: false).map { |node| squish(node.text) }
    end
  end
end
