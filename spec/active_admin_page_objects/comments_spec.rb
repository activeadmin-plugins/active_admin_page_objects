# frozen_string_literal: true

RSpec.describe ActiveAdminPageObjects::Comments do
  let(:page_class) do
    Class.new(ActiveAdminPageObjects::Page) do
      set_url "/admin/customers/{id}"

      section :comments, ActiveAdminPageObjects::Comments
    end
  end
  let(:show) { page_class.new }
  let(:customer) { create_customer }

  def create_comment(body)
    author = AdminUser.first_or_create!(email: "admin@example.com")
    ActiveAdmin::Comment.create!(namespace: "admin", resource: customer, author: author, body: body)
  end

  it "is empty without comments" do
    show.load(id: customer.id)

    expect(show.comments.count).to eq(0)
    expect(show.comments.bodies).to eq([])
    expect(show.comments.authors).to eq([])
    expect(show.comments).to have_no_comment("First comment", wait: 0)
  end

  it "adds a comment" do
    show.load(id: customer.id)
    show.comments.add("First comment")

    expect(show.comments).to have_comment("First comment")
    expect(show.comments.count).to eq(1)
    expect(show.comments.bodies).to eq(["First comment"])
    expect(show.comments.authors).to eq(["admin@example.com"])
    expect(ActiveAdmin::Comment.pluck(:body)).to eq(["First comment"])
  end

  # Without automatic reload, the panel found before the submit goes stale
  # when the page reloads, so #add must look in the new page.
  it "adds a comment without Capybara's automatic reload" do
    Capybara.automatic_reload = false
    show.load(id: customer.id)
    show.comments.add("First comment")
    expect(show.comments).to have_comment("First comment")
  ensure
    Capybara.automatic_reload = true
  end

  # After the reload, the first tab is open and the comments tab is hidden.
  it "adds a comment in a tab that is hidden after the reload" do
    tabbed = Class.new(ActiveAdminPageObjects::Page) do
      set_url "/admin/customers/{id}{?query*}"
      section :comments, ActiveAdminPageObjects::Comments
      section :tabs, ActiveAdminPageObjects::Tabs
    end.new
    tabbed.load(id: customer.id, query: { comments_in_tab: 1 })
    tabbed.tabs.switch("Comments")
    tabbed.comments.add("In a tab")
    expect(tabbed.tabs.current).to eq("Overview")
    expect(ActiveAdmin::Comment.pluck(:body)).to eq(["In a tab"])
  end

  it "reads existing comments" do
    create_comment("First comment")
    create_comment("Second comment")
    show.load(id: customer.id)

    expect(show.comments.count).to eq(2)
    expect(show.comments.bodies).to contain_exactly("First comment", "Second comment")
    expect(show.comments).to have_comment("Second")
    expect(show.comments).to have_no_comment("Third", wait: 0)
  end

  it "deletes a comment by its body" do
    create_comment("First comment")
    create_comment("Second comment")
    show.load(id: customer.id)
    show.comments.delete("First comment")

    expect(show.comments).to have_no_comment("First comment")
    expect(show.comments.bodies).to eq(["Second comment"])
    expect(show.comments.count).to eq(1)
    expect(ActiveAdmin::Comment.pluck(:body)).to eq(["Second comment"])
  end
end
