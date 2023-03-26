class AddLmsNameToRiseUpSessionGroups < ActiveRecord::Migration[7.0]
  def change
    add_column :rise_up_session_groups, :lms_name, :string
  end
end
