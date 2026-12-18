# frozen_string_literal: true

RSpec.describe ActiveAdminPageObjects::ActionItems do
  let(:index) { Pages::CustomerIndex.new }

  before { index.load }

  it "lists the labels" do
    expect(index.action_items.labels).to eq(["New Customer", "Report"])
  end

  it "checks for an item, ignoring case" do
    expect(index.action_items).to have_item("new customer")
    expect(index.action_items).to have_no_item("Delete Customer")
  end

  it "checks for an item on the page, also without the action items container" do
    expect(index).to have_action_item("report")
    expect(index).to have_no_action_item("Delete Customer")
    page.execute_script("document.querySelector('[data-test-action-items]').remove()")
    expect(index).to have_no_action_item("Report")
    expect(index.has_action_item?("Report", wait: 0)).to be(false)
  end

  it "clicks an item" do
    index.action_items.click("New Customer")
    expect(Pages::CustomerForm.new).to have_page_title(text: "New Customer")
  end

  shared_examples "confirmations" do
    before { index.load(query: { "with_confirm_items" => "1" }) }

    it "reads the confirmation of a link, of a button_to button and of its form" do
      items = index.action_items
      expect(items.confirmation_for("purge")).to eq("Purge all customers?")
      expect(items.confirmation_for("Rebuild")).to eq("Rebuild the index?")
      expect(items.confirmation_for("Reindex")).to eq("Reindex now?")
    end

    it "returns nil for an item that asks nothing, or only through Turbo" do
      items = index.action_items
      expect(items.confirmation_for("Report")).to be_nil
      expect(items.confirmation_for("Export")).to be_nil
      expect(items.confirmation_for("Archive")).to be_nil
    end

    it "raises for a missing item" do
      expect { index.action_items.confirmation_for("Delete Customer") }
        .to raise_error(Capybara::ElementNotFound, /Delete Customer/)
    end
  end

  it_behaves_like "confirmations"

  context "with rack_test", driver: :rack_test do
    it_behaves_like "confirmations"
  end

  it "does not read the form's confirmation for a link or a plain button inside it" do
    index.load(query: { "with_confirm_items" => "1" })
    page.execute_script(<<~JS)
      const form = document.querySelector("form[data-confirm]")
      form.insertAdjacentHTML("beforeend", '<a href="#">Inner link</a><button type="button">Inner button</button>')
    JS
    expect(index.action_items.confirmation_for("Inner link")).to be_nil
    expect(index.action_items.confirmation_for("Inner button")).to be_nil
    expect(index.action_items.confirmation_for("Reindex")).to eq("Reindex now?")
  end

  it "raises for the dropdown removed in ActiveAdmin 4" do
    expect { index.action_items.dropdown("More") }
      .to raise_error(ActiveAdminPageObjects::RemovedInActiveAdmin4, /action item dropdown/)
  end
end
