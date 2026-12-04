# frozen_string_literal: true

RSpec.describe ActiveAdminPageObjects::Panel do
  it "is declared by title on a page" do
    dashboard = Pages::Dashboard.new
    dashboard.load
    expect(dashboard).to have_welcome
    expect(dashboard.welcome.title).to eq("Welcome")
    expect(dashboard.welcome.body).to have_text("Hello from the dashboard.")
  end

  shared_examples "panel links" do
    it "lists the links of the body with their paths" do
      dashboard = Pages::Dashboard.new
      dashboard.load
      expect(dashboard.welcome.links).to eq(
        [{ text: "Customers", href: "/admin/customers" }, { text: "Docs", href: "https://example.com/docs" }]
      )
      expect(dashboard.panel("Stats").links).to eq([])
    end

    it "tells a panel from the panel nested in it" do
      dashboard = Pages::Dashboard.new
      dashboard.load
      expect(dashboard.panel("Inner stats").body).to have_text("Nested.")
      expect(dashboard.panel("Overview").title).to eq("Overview")
      expect(dashboard.panel("Inner stats").title).to eq("Inner stats")
    end
  end

  it_behaves_like "panel links"

  context "with rack_test", driver: :rack_test do
    it_behaves_like "panel links"
  end

  shared_examples "a title with a count" do
    it "is found by a regexp title" do
      show = Pages::DocumentShow.new
      show.load(id: create_document.id)
      expect(show.routes.title).to eq("Possible Routes (2)")
      expect(show.routes.body).to have_text("Two routes.")
      expect(show.panel(/routes \(2\)/i).title).to eq("Possible Routes (2)")
      expect(show.panel("possible routes (2)").title).to eq("Possible Routes (2)")
      expect(show).to have_selector(:active_admin_panel, /\APossible Routes/)
      expect(show).to have_no_selector(:active_admin_panel, "Possible Routes")
      expect(show).to have_no_selector(:active_admin_panel, /\ARoutes/)
    end
  end

  it_behaves_like "a title with a count"

  context "with rack_test", driver: :rack_test do
    it_behaves_like "a title with a count"
  end

  shared_examples "panel table" do
    it "reads the table_for of a panel through a nested section" do
      show = Pages::DocumentShow.new
      show.load(id: create_document(name: "Contract").id)
      history = show.history.table
      expect(history).to have_header_names("Name", "State")
      expect(history).to have_row_with(:name, "Contract")
      expect(history.row_with(:name, "Contract")).to have_cell(:state, exact_text: "draft")
      expect(history).to have_exact_columns
    end
  end

  it_behaves_like "panel table"

  context "with rack_test", driver: :rack_test do
    it_behaves_like "panel table"
  end

  shared_examples "panel status tags" do
    it "finds the status tags in the body" do
      dashboard = Pages::Dashboard.new
      dashboard.load
      health = dashboard.panel("Health")
      expect(health.status_tags.map(&:label)).to eq(%w[Active Yes Waiting])
      expect(health.status_tags.map(&:status)).to eq(%w[active yes pending])
      expect(health).to have_status_tag("ACTIVE")
      expect(health).to have_status_tag("Waiting", status: :pending)
      expect(health).to have_status_tag(type: true)
      expect(health).to have_status_tag(/wait/i)
      expect(health).to have_status_tag(count: 3)
      expect(health).to have_no_status_tag("Waiting", status: :active, wait: 0)
      expect(health).to have_no_status_tag("Wait", wait: 0)
      expect(dashboard.panel("Stats")).to have_no_status_tag(wait: 0)
      expect(dashboard.panel("Stats").status_tags).to eq([])
    end

    it "refuses both status: and type:" do
      dashboard = Pages::Dashboard.new
      dashboard.load
      expect { dashboard.panel("Health").has_status_tag?(status: :yes, type: :yes) }.to raise_error(ArgumentError)
    end
  end

  it_behaves_like "panel status tags"

  context "with rack_test", driver: :rack_test do
    it_behaves_like "panel status tags"
  end

  it "is found by title on a show page" do
    customer = create_customer(notes: "Pays late")
    show = Pages::CustomerShow.new
    show.load(id: customer.id)
    expect(show.notes.body).to have_text("Pays late")
    expect(show.panel("NOTES").title).to eq("Notes")
    expect(show).to have_no_selector(:active_admin_panel, "Missing")
  end
end
