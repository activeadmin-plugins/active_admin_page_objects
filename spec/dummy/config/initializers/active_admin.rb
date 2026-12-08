# frozen_string_literal: true

ActiveAdmin.setup do |config|
  config.site_title = "Page Objects Dummy"
  # No Devise: a fake signed-in user fills the user menu.
  config.authentication_method = false
  config.current_user_method = :current_admin_user
  config.logout_link_path = "/admin"
  config.comments = false
  config.batch_actions = true
end

# The predicates of DatetimeRangeInput.
Ransack.configure do |config|
  %w[gteq lteq].product(%w[datetime datetime_picker]).each do |predicate, suffix|
    config.add_predicate "#{predicate}_#{suffix}", arel_predicate: predicate, type: :datetime
  end
end
