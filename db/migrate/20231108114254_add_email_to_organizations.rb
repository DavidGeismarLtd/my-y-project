class AddEmailToOrganizations < ActiveRecord::Migration[7.0]
  def change
    add_column :organizations, :email, :string
  end
end
