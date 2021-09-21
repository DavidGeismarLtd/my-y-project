class DropSuperAdmins < ActiveRecord::Migration[6.0]
  def change
    drop_table :super_admins
  end
end
