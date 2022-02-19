class AddPrimaryKeyToArgumentArgumentables < ActiveRecord::Migration[6.1]
  def change
    add_column :arguments_argumentables, :id, :primary_key
  end
end
