# frozen_string_literal: true

module ActiveAdminPageObjects
  # The comments panel of a show page. Declare it on the page:
  #
  #   section :comments, ActiveAdminPageObjects::Comments
  class Comments < Section
    selector_key :comments

    # The number in the "Comments (N)" title, 0 without one.
    # @return [Integer]
    def count
      find(:active_admin, :comments_title).text[/\((\d+)\)/, 1].to_i
    end

    # The comment body texts, in page order.
    # @return [Array<String>]
    def bodies
      all(:active_admin, :comment_body, wait: false).map { |el| el.text.strip }
    end

    # The comment author texts, in page order.
    # @return [Array<String>]
    def authors
      all(:active_admin, :comment_author, wait: false).map { |el| el.text.strip }
    end

    # True when a comment body contains +text+. Pass `exact_text:` for a full match.
    def has_comment?(text, **options)
      has_css?(sel(:comment_body), text: text, **options)
    end

    # Waits until no comment body contains +text+.
    def has_no_comment?(text, **options)
      has_no_css?(sel(:comment_body), text: text, **options)
    end

    # Types +text+ into the comment form and submits it.
    # @raise [Capybara::ExpectationNotMet] when the comment does not show up
    def add(text)
      find(:active_admin, :comment_input).set(text)
      session = root_element.session
      find(:active_admin, :comment_submit).click
      # The submit reloads the page, so this panel's node goes stale: look in the
      # new page. The panel may sit in a tab that the reload hides.
      session.document.synchronize do
        open_hidden_tab(session)
        session.assert_selector(:css, "#{sel(:comments)} #{sel(:comment_body)}", text: text, wait: false)
      end
    end

    # Deletes the comment whose body contains +text+, accepting the browser confirmation.
    def delete(text)
      link = comment_for(text).find(:active_admin, :comment_delete)
      accept_confirm { link.click }
    end

    private

    def open_hidden_tab(session)
      panel = session.find(:css, sel(:comments), visible: :all, wait: false)
      return if panel.visible?

      tab = panel.find(:xpath, "ancestor::div[@id][parent::div[contains(@class, 'tab-content')]]", visible: :all)
      session.find(:css, "#{sel(:tab_link)}[href='##{tab[:id]}']").click
    end

    def comment_for(text)
      root_element.synchronize do
        all(:active_admin, :comment, wait: false).find do |comment|
          comment.has_css?(sel(:comment_body), text: text, wait: false)
        end || raise(Capybara::ElementNotFound, "no comment containing #{text.inspect}")
      end
    end
  end
end
