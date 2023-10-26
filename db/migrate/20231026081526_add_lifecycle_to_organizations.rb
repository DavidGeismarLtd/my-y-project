class AddLifecycleToOrganizations < ActiveRecord::Migration[7.0]
  def change
    add_column :organizations, :lifecycle, :string, default: 'live'
  end
end
