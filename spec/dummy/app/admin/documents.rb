# frozen_string_literal: true

# Not in the menu. It holds what the customer pages cannot take without
# changing their declared elements: a file input, disabled inputs and a
# title with a count, and the comments.
ActiveAdmin.register Document do
  menu false
  config.comments = true
  permit_params :name, :attachment, :state, :kind, :code, :archived, attachment: []

  filter :name

  index do
    id_column
    column :name
  end

  show do
    attributes_table do
      row :name
      row :attachment_name
    end
    # A second attributes table, in a panel. The code is blank: the empty marker.
    panel "Details" do
      attributes_table_for resource do
        row :state
        row :code
      end
    end
    panel "History" do
      table_for [resource] do
        column :name
        column :state
      end
    end
    panel "Possible Routes (2)" do
      para "Two routes."
    end
    active_admin_comments_for(resource)
    # `?hide_comments=1` hides the comments panel, as a closed tab would.
    script "document.getElementById('active-admin-comments-form').hidden = true;".html_safe if params[:hide_comments]
  end

  form do |f|
    f.inputs do
      f.input :name
      # `?multiple_files=1` takes several files in one input.
      f.input :attachment, as: :file, input_html: { multiple: params[:multiple_files].present? }
      f.input :code, input_html: { disabled: true }
      f.input :state, as: :select, collection: Document::STATES, input_html: { disabled: true }
      f.input :kind, as: :radio, collection: Document::KINDS, input_html: { disabled: true }
      f.input :archived, as: :boolean, input_html: { disabled: true }
    end
    f.actions
  end
end
