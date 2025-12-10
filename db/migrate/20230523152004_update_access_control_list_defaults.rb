class UpdateAccessControlListDefaults < ActiveRecord::Migration[7.0]
  def up
    change_column :users, :access_control_list, :jsonb, default: ::AccessControlListTemplates.account_owner_level
  end

  def down
    change_column :users, :access_control_list, :jsonb, default: ::AccessControlListTemplates.account_owner_level
  end
end
