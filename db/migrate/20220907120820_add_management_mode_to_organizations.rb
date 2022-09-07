class AddManagementModeToOrganizations < ActiveRecord::Migration[6.1]
  def change
    add_column :organizations, :management_mode, :string, default: 'buy'
  end
end
