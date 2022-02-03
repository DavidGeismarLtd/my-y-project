class AddHumanNameToAccount < ActiveRecord::Migration[6.1]
  def change
    add_column :accounts, :human_name, :string
  end
end
