# frozen_string_literal: true

RSpec.describe ActiveAdminPageObjects::BatchActions do
  let(:index) { Pages::CustomerIndex.new }
  let(:batch_actions) { index.batch_actions }
  let!(:customers) { create_customers(3) }

  before { index.load }

  it "lists actions by label or name" do
    expect(batch_actions).to have_action("Flag Selected")
    expect(batch_actions).to have_action("delete selected")
    expect(batch_actions).to have_action(:archive)
    expect(batch_actions).to have_no_action("Export Selected")
    expect(batch_actions).to have_no_action(:export)
  end

  it "applies an action without confirmation to selected rows" do
    index.table.row(customers.first.id).select
    index.table.row(customers.last.id).select
    batch_actions.apply("Flag Selected")
    expect(index.flashes).to have_flash(:notice, "Flagged 2 customers")
  end

  # The button toggles the menu: a second click would close it.
  it "applies an action when the menu is already open" do
    batch_actions.select_all
    find(:active_admin, :batch_actions_button).click
    expect(batch_actions).to have_selector(:active_admin, :batch_action_item, text: "Flag Selected")
    batch_actions.apply("Flag Selected")
    expect(index.flashes).to have_flash(:notice, "Flagged 3 customers")
  end

  it "applies an action after accepting its confirmation" do
    batch_actions.select_all
    batch_actions.apply(:archive)
    expect(index.flashes).to have_flash(:notice, "Archived 3 customers")
  end

  it "clicks an action that the app refuses, waiting for nothing" do
    index.table.row(customers.first.id).select
    # An app may check the selection before ActiveAdmin submits the form.
    page.execute_script(<<~JS)
      document.addEventListener("click", function (event) {
        if (!event.target.closest('[data-batch-action-item][data-action="flag"]')) return;
        event.preventDefault();
        event.stopImmediatePropagation();
        document.body.insertAdjacentHTML("beforeend", '<p id="refused">Select at least two customers</p>');
      }, true);
    JS
    expect(batch_actions.click("Flag Selected")).to be_nil
    expect(page).to have_css("#refused")
    expect(page).to have_no_text("Flagged")
  end

  it "clicks an action and leaves its confirmation to the spec" do
    batch_actions.select_all
    dismiss_confirm { batch_actions.click(:archive) }
    expect(page).to have_no_text("Archived")
    accept_confirm { batch_actions.click(:archive) }
    expect(index.flashes).to have_flash(:notice, "Archived 3 customers")
  end

  it "applies the default destroy action" do
    index.table.row(customers.first.id).select
    batch_actions.apply("Delete Selected")
    expect(index.flashes).to have_flash(:notice, "Successfully deleted 1 customer")
    expect(index.table).to have_rows(count: 2)
  end

  it "raises for a missing action" do
    batch_actions.select_all
    expect { batch_actions.apply("Export Selected") }.to raise_error(Capybara::ElementNotFound, /Export Selected/)
  end
end
