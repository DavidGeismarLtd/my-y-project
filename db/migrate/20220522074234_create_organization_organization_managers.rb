class CreateOrganizationOrganizationManagers < ActiveRecord::Migration[6.1]
  def change
    create_table :organizations_users do |t|
      t.references :organization
      t.references :user
      t.timestamps
    end
    add_index :organizations_users, [:organization_id, :user_id], unique: true
  end
end
