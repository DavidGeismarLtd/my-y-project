class AddSuperAdminToAdministrators < ActiveRecord::Migration[6.0]
  def change
    add_column :administrators, :super_admin, :boolean, default: false
  end
end
