class AddRiseUpSessioGroupEnabled < ActiveRecord::Migration[7.0]
  def change
    add_column :accounts, :rise_up_session_groups_enabled, :boolean, default: false
  end
end
