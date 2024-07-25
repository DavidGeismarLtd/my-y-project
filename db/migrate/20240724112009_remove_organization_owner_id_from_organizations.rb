class RemoveOrganizationOwnerIdFromOrganizations < ActiveRecord::Migration[7.0]
  def change
    remove_column :organizations, :organization_owner_id, :bigint
  end
end
