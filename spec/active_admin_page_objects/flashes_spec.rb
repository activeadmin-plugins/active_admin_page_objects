# frozen_string_literal: true

RSpec.describe ActiveAdminPageObjects::Flashes do
  let(:index) { Pages::CustomerIndex.new }

  before do
    index.load
    index.action_items.click("Report")
  end

  it "checks flashes by type and text" do
    expect(index.flashes).to have_flash(:alert, "Report is not ready")
    expect(index.flashes).to have_flash(:error, "Report failed")
    expect(index.flashes).to have_flash(:error)
    expect(index.flashes).to have_no_flash(:notice)
    expect(index.flashes).to have_no_flash(:warning)
    expect(index.flashes).to have_no_flash(:alert, "Report failed")
  end

  it "lists the messages" do
    expect(index.flashes.messages).to eq(["Report is not ready", "Report failed", "Report queued"])
    expect(index.flashes.messages(:error)).to eq(["Report failed"])
  end

  it "checks a type the app adds" do
    expect(index.flashes).to have_flash(:ok_message, "Report queued")
    expect(index.flashes).to have_flash("ok_message")
    expect(index.flashes).to have_no_flash(:authorize_error)
    expect(index.flashes.messages(:ok_message)).to eq(["Report queued"])
  end

  it "rejects a type that is not a name" do
    expect { index.flashes.has_flash?("") }.to raise_error(ArgumentError, /flash type/)
    expect { index.flashes.has_flash?(nil) }
      .to raise_error(ArgumentError, /flash type must be a non-empty Symbol or String, got nil/)
    expect { index.flashes.has_no_flash?(nil) }.to raise_error(ArgumentError, /flash type/)
    expect { index.flashes.messages(42) }.to raise_error(ArgumentError, /got 42/)
  end

  it "finds no flash on a page without flashes" do
    index.load
    expect(index.flashes).to have_no_flash(:notice)
    expect(index.flashes.messages).to eq([])
  end
end
