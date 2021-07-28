class AddDefaultTypeToUsers < ActiveRecord::Migration[6.0]
  def up
    change_column_default :users, :type, 'Customer'
  end

  def down
    change_column_default :users, :type, nil
  end
end
