# frozen_string_literal: true

RSpec.describe ActiveAdminPageObjects::Comments do
  let(:page_class) do
    Class.new(ActiveAdminPageObjects::Page) do
      set_url "/admin/documents/{id}"

      section :comments, ActiveAdminPageObjects::Comments
    end
  end
  let(:show) { page_class.new }
  let(:document) { create_document }

  before { ActiveAdmin::Comment.delete_all }

  def create_comment(body)
    author = AdminUser.find_or_create_by!(name: "Demo Admin")
    ActiveAdmin::Comment.create!(namespace: "admin", resource: document, author: author, body: body)
  end

  it "is empty without comments" do
    show.load(id: document.id)

    expect(show.comments.count).to eq(0)
    expect(show.comments.bodies).to eq([])
    expect(show.comments.authors).to eq([])
    expect(show.comments).to have_no_comment("First comment", wait: 0)
  end

  it "adds a comment" do
    show.load(id: document.id)
    show.comments.add("First comment")

    expect(show.comments).to have_comment("First comment")
    expect(show.comments.count).to eq(1)
    expect(show.comments.bodies).to eq(["First comment"])
    expect(show.comments.authors).to eq(["Demo Admin"])
    expect(ActiveAdmin::Comment.pluck(:body)).to eq(["First comment"])
  end

  # Capybara reloads a stale node by default. Without that, the panel's node
  # goes stale when the page reloads, so #add must look in the new page.
  it "adds a comment without Capybara's automatic reload" do
    Capybara.automatic_reload = false
    show.load(id: document.id)
    show.comments.add("First comment")
    expect(show.comments).to have_comment("First comment")
  ensure
    Capybara.automatic_reload = true
  end

  # A theme may hide the panel, as in a tab that the reload closes, and
  # override #reveal_comments to show it again.
  it "lets an extension show the panel that the reload hides" do
    revealing = Class.new(described_class) do
      private

      def reveal_comments(panel)
        return if panel.visible?

        panel.session.execute_script("arguments[0].hidden = false", panel)
      end
    end
    tabbed = Class.new(ActiveAdminPageObjects::Page) do
      set_url "/admin/documents/{id}{?query*}"
      section :comments, revealing
    end.new
    tabbed.load(id: document.id, query: { hide_comments: 1 })
    page.execute_script("document.querySelector('#{ActiveAdminPageObjects.selector(:comments)}').hidden = false")
    tabbed.comments.add("In a tab")
    expect(tabbed.comments).to have_comment("In a tab")
  end

  it "fails when the panel stays hidden after the reload" do
    show_hidden = Class.new(ActiveAdminPageObjects::Page) do
      set_url "/admin/documents/{id}{?query*}"
      section :comments, ActiveAdminPageObjects::Comments
    end.new
    show_hidden.load(id: document.id, query: { hide_comments: 1 })
    page.execute_script("document.querySelector('#{ActiveAdminPageObjects.selector(:comments)}').hidden = false")
    expect { Capybara.using_wait_time(1) { show_hidden.comments.add("Hidden") } }
      .to raise_error(Capybara::ExpectationNotMet)
    expect(ActiveAdmin::Comment.pluck(:body)).to eq(["Hidden"])
  end

  it "reads existing comments" do
    create_comment("First comment")
    create_comment("Second comment")
    show.load(id: document.id)

    expect(show.comments.count).to eq(2)
    expect(show.comments.bodies).to eq(["First comment", "Second comment"])
    expect(show.comments.authors).to eq(["Demo Admin", "Demo Admin"])
    expect(show.comments).to have_comment("Second")
    expect(show.comments).to have_no_comment("Third", wait: 0)
  end

  it "deletes a comment by its body" do
    create_comment("First comment")
    create_comment("Second comment")
    show.load(id: document.id)
    show.comments.delete("First comment")

    expect(show.comments).to have_no_comment("First comment")
    expect(show.comments.bodies).to eq(["Second comment"])
    expect(show.comments.count).to eq(1)
    expect(ActiveAdmin::Comment.pluck(:body)).to eq(["Second comment"])
  end

  it "raises when no comment has the text to delete" do
    create_comment("First comment")
    show.load(id: document.id)

    expect { show.comments.delete("Missing") }.to raise_error(Capybara::ElementNotFound, /Missing/)
  end

  context "with rack_test", driver: :rack_test do
    it "reads existing comments" do
      create_comment("First comment")
      show.load(id: document.id)

      expect(show.comments.count).to eq(1)
      expect(show.comments.bodies).to eq(["First comment"])
      expect(show.comments.authors).to eq(["Demo Admin"])
    end
  end
end
