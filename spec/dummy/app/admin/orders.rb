# frozen_string_literal: true

ActiveAdmin.register Order do
  menu parent: "Catalog"

  filter :reference, filters: %i[not_eq eq]
  filter :quantity
  filter :customer
  filter :state, as: :select, collection: Order::STATES

  collection_action :combined_refund, method: %i[get post] do
    if request.post?
      description = params.dig(:batch_action_form_inputs, :description)
      redirect_to collection_path, notice: "Refund #{description} for #{params[:collection_selection]&.size.to_i} orders"
    end
  end

  index do
    id_column
    column :reference
    column :state
    column :quantity
    column :customer
  end
end
