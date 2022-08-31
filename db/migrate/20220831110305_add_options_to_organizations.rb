class AddOptionsToOrganizations < ActiveRecord::Migration[6.1]
  def change
    add_column :organizations, :enable_budget_mode, :boolean, default: false
    add_column :organizations, :enable_collaborator_upload, :boolean, default: false
  end
end
