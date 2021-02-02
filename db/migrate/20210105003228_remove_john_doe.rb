class RemoveJohnDoe < ActiveRecord::Migration[6.0]
  def up
    change_column_default :users, :first_name, nil
    change_column_default :users, :last_name, nil
  end

  def down
    change_column_default :users, :first_name, 'John'
    change_column_default :users, :last_name, 'Doe'
  end
end
