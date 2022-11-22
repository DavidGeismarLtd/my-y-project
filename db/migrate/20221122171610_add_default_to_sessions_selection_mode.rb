class AddDefaultToSessionsSelectionMode < ActiveRecord::Migration[6.1]
  def change
    change_column_default :products, :sessions_selection_mode, 'automatic_earliest_start_date_with_future_end_date'
  end
end
