# frozen_string_literal: true

class Document < ActiveRecord::Base
  STATES = %w[draft published].freeze
  KINDS = %w[Memo Invoice].freeze

  attr_reader :attachment

  def self.ransackable_attributes(_auth = nil) = %w[id name state]
  def self.ransackable_associations(_auth = nil) = []

  # Keeps the names of the uploaded files, which is all the specs need of them.
  # A `multiple` input sends an Array with a blank first entry.
  def attachment=(files)
    @attachment = files
    self.attachment_name = Array(files).compact_blank.map(&:original_filename).join(", ")
  end
end
