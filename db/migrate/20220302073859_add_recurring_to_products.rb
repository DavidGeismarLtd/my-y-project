class AddRecurringToProducts < ActiveRecord::Migration[6.1]
  def change
    add_column :products, :price_recurring_interval, :string
  end
end
