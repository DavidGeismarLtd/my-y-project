class CreateRoles < ActiveRecord::Migration[7.0]
  def change
    create_table :roles do |t|
      t.string :name, null: false, unique: true

      t.timestamps
    end
    add_index :roles, :name, unique: true

    ['Admin', 'Customer', 'Manager', 'Collaborator', 'AccountOwner', "OrganizationOwner"].each do |role_name|
      Role.find_or_create_by!(name: role_name)
    end
  end
end
