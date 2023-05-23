class UpdateAccessControlListDefaults < ActiveRecord::Migration[7.0]
  def up
    change_column :users, :access_control_list, :jsonb, default: ::AccessControlListTemplates.account_owner_level

    Manager.find_each do |manager|
      new_access_control_list = if manager.access_control_list.is_a?(Hash)
                                  manager.access_control_list
                                else
                                  JSON.parse(manager.access_control_list)
                                end
      new_access_control_list['payment_transaction'][:index] = true
      manager.update!(access_control_list: new_access_control_list)
    end
  end

  def down
    change_column :users, :access_control_list, :jsonb, default: ::AccessControlListTemplates.account_owner_level
  end
end
