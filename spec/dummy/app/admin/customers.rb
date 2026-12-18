# frozen_string_literal: true

ActiveAdmin.register Customer do
  menu priority: 2
  config.per_page = 5

  permit_params :name, :email, :external_id, :status, :balance, :active, :category_id, :notes,
                :website, :phone, :password, :tier, :signed_on, channels: []

  scope :all, default: true
  scope(:active) { |customers| customers.where(active: true) }
  scope(:inactive) { |customers| customers.where(active: false) }

  filter :name
  filter :email
  filter :external_id
  filter :balance
  filter :status, as: :select, collection: Customer::STATUSES
  filter :category
  filter :active
  filter :created_at
  # `?with_tier_filter=1` adds a check_boxes filter.
  filter :tier, as: :check_boxes, collection: Customer::TIERS, if: proc { params[:with_tier_filter] }
  # `?with_datetime_filter=date`, `datetime-local` or `picker` adds a DatetimeRangeInput.
  filter :updated_at, as: :datetime_range, if: proc { params[:with_datetime_filter] }
  # A filter that offers one predicate.
  filter :name_or_email, as: :string, filters: [:cont], if: proc { params[:with_contains_filter] }

  batch_action :flag do |ids|
    redirect_to collection_path, notice: "Flagged #{ids.size} customers"
  end

  batch_action :archive, confirm: "Archive the selected customers?" do |ids|
    redirect_to collection_path, notice: "Archived #{ids.size} customers"
  end

  action_item :report, only: :index do
    link_to "Report", report_admin_customers_path, class: "action-item-button"
  end

  # `?with_confirm_items=1`: items that ask before they act, and one whose
  # confirmation only Turbo reads.
  action_item :confirms, only: :index, if: proc { params[:with_confirm_items] } do
    # The report route takes GET only.
    button = { method: :get, class: "action-item-button" }
    items = [
      link_to("Purge", report_admin_customers_path, class: "action-item-button", data: { confirm: "Purge all customers?" }),
      button_to("Rebuild", report_admin_customers_path, **button, data: { confirm: "Rebuild the index?" }),
      button_to("Reindex", report_admin_customers_path, **button, form: { data: { confirm: "Reindex now?" } }),
      button_to("Export", report_admin_customers_path, **button),
      link_to("Archive", report_admin_customers_path, class: "action-item-button", data: { turbo_confirm: "Archive all?" })
    ]
    safe_join(items)
  end

  collection_action :report do
    flash[:alert] = "Report is not ready"
    flash[:error] = "Report failed"
    redirect_to collection_path
  end

  index do
    selectable_column
    id_column
    # `?with_totals=1` adds the activeadmin_table_footer totals row.
    totals = params[:with_totals].present?
    column :name, **(totals ? { footer: "Total" } : {})
    column :email
    column :external_id
    column(:status) { |customer| status_tag customer.status }
    column :balance, **(totals ? { footer: :sum } : {})
    column :active
    column :category
    column "Created", :created_at
    column :notes if params[:with_notes]
    if params[:with_flags]
      column :flags do |customer|
        status_tag customer.status
        status_tag customer.active
      end
    end
    actions
  end

  show do
    attributes_table do
      row :name
      row :email
      row :external_id
      row(:status) { |customer| status_tag customer.status }
      row :balance
      row :category
      row "Signed up", &:created_at
    end
    panel "Notes" do
      para resource.notes
    end
  end

  form do |f|
    f.semantic_errors
    f.inputs do
      f.input :name, as: :string
      f.input :email, as: :email
      f.input :external_id, as: :string
      f.input :status, as: :select, collection: Customer::STATUSES, input_html: { "aria-hidden": params[:aria_hidden_status] }
      f.input :category, as: :select
      f.input :balance, as: :number
      f.input :active, as: :boolean
      f.input :notes, as: :text, input_html: { maxlength: 200 }
      f.input :website, as: :url
      f.input :phone, as: :phone
      f.input :password, as: :password
      f.input :tier, as: :radio, collection: Customer::TIERS
      # `?channels_select=1` renders channels as a multiple select.
      if params[:channels_select]
        f.input :channels, as: :select, collection: Customer::CHANNELS, multiple: true
      else
        f.input :channels, as: :check_boxes, collection: Customer::CHANNELS
      end
      f.input :signed_on, as: :date_picker
      # `?with_memo=1` adds an attribute whose name starts with an underscore.
      f.input :_memo, as: :string if params[:with_memo]
    end
    f.actions
  end
end
