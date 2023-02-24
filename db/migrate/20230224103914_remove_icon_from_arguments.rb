class RemoveIconFromArguments < ActiveRecord::Migration[7.0]
  def change
    remove_column :arguments, :icon, :string
  end
end
