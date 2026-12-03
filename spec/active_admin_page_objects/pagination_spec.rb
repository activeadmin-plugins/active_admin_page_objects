# frozen_string_literal: true

# The dummy app shows 5 customers per page.
RSpec.describe ActiveAdminPageObjects::Pagination do
  let(:index) { Pages::CustomerIndex.new }
  let(:pagination) { index.pagination }

  shared_examples "pagination" do
    before do
      create_customers(12)
      index.load
    end

    it "goes to a page by number" do
      expect(pagination.current_page).to eq(1)
      pagination.go_to(3)
      expect(pagination).to have_current_page(3)
      expect(pagination).to have_no_current_page(1)
      expect(index.table).to have_rows(count: 2)
    end

    it "steps forward and back" do
      pagination.next_page
      expect(pagination).to have_current_page(2)
      pagination.next_page
      expect(pagination).to have_current_page(3)
      pagination.previous_page
      expect(pagination).to have_current_page(2)
      expect(pagination.current_page).to eq(2)
    end
  end

  it_behaves_like "pagination"

  context "with rack_test", driver: :rack_test do
    it_behaves_like "pagination"
  end

  it "is not rendered for a single page" do
    create_customers(2)
    index.load
    expect(index).to have_no_pagination
  end

  describe ActiveAdminPageObjects::PaginationInfo do
    let(:info) { index.pagination_info }

    shared_examples "pagination info" do
      it "reads the shown rows and the total over several pages" do
        create_customers(12)
        index.load
        expect(info.text).to eq("Showing 1-5 of 12")
        expect(info.range).to eq(1..5)
        expect(info.total).to eq(12)
        expect(info).to have_total(12)
        expect(info).to have_no_total(5, wait: 0)
        index.pagination.go_to(3)
        expect(info).to have_text("Showing 11-12 of 12")
        expect(info.range).to eq(11..12)
      end

      it "reads a single page" do
        create_customers(2)
        index.load
        expect(info.text).to eq("Showing all 2")
        expect(info.range).to eq(1..2)
        expect(info.total).to eq(2)
      end

      it "reads a single record" do
        create_customers(1)
        index.load
        expect(info.range).to eq(1..1)
        expect(info.total).to eq(1)
      end
    end

    it_behaves_like "pagination info"

    # `pagination_total: false` and an empty collection, as ActiveAdmin writes them.
    it "reads a line without a total and an empty one" do
      create_customers(2)
      index.load
      line = ActiveAdminPageObjects.selector(:pagination_info)
      page.execute_script("document.querySelector('#{line}').innerHTML = 'Showing <b>1-5</b>'")
      expect(info).to have_no_total(2)
      expect(info.total).to be_nil
      expect(info.range).to eq(1..5)
      page.execute_script("document.querySelector('#{line}').innerHTML = 'No Customers found'")
      expect(info).to have_total(0)
      expect(info.range).to be_nil
    end

    context "with rack_test", driver: :rack_test do
      it_behaves_like "pagination info"
    end
  end
end
