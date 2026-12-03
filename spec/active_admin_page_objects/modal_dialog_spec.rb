# frozen_string_literal: true

RSpec.describe ActiveAdminPageObjects::ModalDialog do
  let(:index) { Pages::CustomerIndex.new }
  let(:dialog) { index.modal_dialog }

  def open_batch_action(label)
    find("#collection_selection_toggle_all").check
    find(".batch_actions_selector a.dropdown_menu_button").click
    click_link label
  end

  before do
    create_customers(3)
    index.load
  end

  it "asks for input, fills it and confirms" do
    open_batch_action("Set Status Selected")

    expect(dialog.title).to eq("Are you sure you want to do this?")
    expect(dialog).to have_field("status")
    expect(dialog).to have_no_field("missing", wait: 0)
    expect(dialog).to have_field("status", type: "select", disabled: false)
    expect(dialog).to have_no_field("status", type: "textarea", wait: 0)
    dialog.fill("status", with: "pending")
    expect(dialog).to have_field("status", with: "pending")
    expect(dialog).to have_no_field("status", with: "closed", wait: 0)
    dialog.confirm

    expect(index.flashes).to have_flash(:notice, "Set pending on 3 customers")
  end

  # Typing twice reaches a closed picker: an Escape then would close the dialog.
  it "types a date and keeps the dialog open" do
    open_batch_action("Schedule Selected")
    dialog.fill("on", with: Date.new(2026, 1, 15))
    dialog.fill("on", with: "2026-02-01")

    expect(index).to have_modal_dialog(wait: 0)
    expect(page).to have_no_css("#ui-datepicker-div", visible: true, wait: 0)
    dialog.confirm

    expect(index.flashes).to have_flash(:notice, "Scheduled 3 customers on 2026-02-01")
  end

  it "closes on cancel without running the action" do
    open_batch_action("Set Status Selected")
    expect(dialog.title).to eq("Are you sure you want to do this?")
    dialog.cancel

    expect(index).to have_no_modal_dialog
    expect(index.flashes).to have_no_flash(:notice)
    # The page is still the index with its rows, so the action had its chance to run.
    expect(index.table).to have_rows(count: 3)
    expect(Customer.where(status: "pending")).to be_empty
    expect(Customer.count).to eq(3)
  end

  it "shows the custom confirmation of an action" do
    open_batch_action("Archive Selected")

    expect(dialog.title).to eq("Archive the selected customers?")
    expect(dialog).to have_no_field("status", wait: 0)
    dialog.confirm

    expect(index.flashes).to have_flash(:notice, "Archived 3 customers")
  end

  # An app may keep OK disabled until the dialog loads its content.
  it "waits for a disabled OK to be enabled" do
    open_batch_action("Archive Selected")
    page.execute_script(<<~JS)
      var ok = document.querySelector(".ui-dialog-buttonset button");
      ok.disabled = true;
      setTimeout(function () { ok.disabled = false; }, 300);
    JS
    dialog.confirm

    expect(index.flashes).to have_flash(:notice, "Archived 3 customers")
  end
end
