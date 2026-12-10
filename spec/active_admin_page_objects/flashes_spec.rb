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
    expect(index.flashes).to have_no_flash(:alert, "Report failed")
  end

  it "lists the messages" do
    expect(index.flashes.messages).to eq(["Report is not ready", "Report failed"])
    expect(index.flashes.messages(:error)).to eq(["Report failed"])
  end

  it "rejects a type ActiveAdmin does not render" do
    expect { index.flashes.has_flash?(:warning) }.to raise_error(ArgumentError, /flash type/)
    expect { index.flashes.has_flash?(nil) }.to raise_error(ArgumentError, /flash type must be one of .*got nil/)
    expect { index.flashes.has_no_flash?(nil) }.to raise_error(ArgumentError, /flash type/)
    expect { index.flashes.messages(42) }.to raise_error(ArgumentError, /got 42/)
  end

  shared_examples "flash checks on the page" do
    it "checks flashes by type and text" do
      expect(index).to have_flash(:alert, "Report is not ready")
      expect(index).to have_flash(:error)
      expect(index).to have_no_flash(:notice)
      expect(index).to have_no_flash(:alert, "Report failed")
      expect(index.has_flash?(:notice, wait: 0)).to be(false)
      expect(index.has_no_flash?(:error, wait: 0)).to be(false)
    end

    it "has no flash on a page without the flash container" do
      index.load
      expect(index).to have_no_flashes
      expect(index).to have_no_flash(:error)
      expect(index).to have_no_flash(:notice, "Saved")
      expect(index.has_flash?(:error, wait: 0)).to be(false)
      expect { index.has_no_flash?(:warning) }.to raise_error(ArgumentError, /flash type/)
    end
  end

  it_behaves_like "flash checks on the page"

  context "with rack_test", driver: :rack_test do
    it_behaves_like "flash checks on the page"
  end

  it "waits for a flash and its container" do
    index.load
    page.execute_script(<<~JS)
      setTimeout(() => document.querySelector("[data-test-page-header]")
        .insertAdjacentHTML("afterend", '<div><div class="bg-green-50">Saved</div></div>'), 300);
    JS
    expect(index).to have_flash(:notice, "Saved")
    page.execute_script(<<~JS)
      setTimeout(() => document.querySelector("[data-test-page-header] + div").remove(), 300);
    JS
    expect(index).to have_no_flash(:notice)
  end
end
