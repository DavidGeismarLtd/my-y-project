class RemoveDefaultForSessionsSelectionMode < ActiveRecord::Migration[7.0]
  def change
    change_column_default(:products, :sessions_selection_mode, nil)
  end
end
