class AddSessionSelectionModeToProducts < ActiveRecord::Migration[6.1]
  def change
    add_column :products, :sessions_selection_mode, :string, default: nil
  end
end
