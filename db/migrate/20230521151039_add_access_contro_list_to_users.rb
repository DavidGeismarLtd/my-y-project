class AddAccessControListToUsers < ActiveRecord::Migration[7.0]
  def change
    add_column :users, :access_control_list, :jsonb, default: AccessControlListTemplates.account_owner_level
  end
end
