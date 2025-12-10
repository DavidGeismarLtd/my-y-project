class AddDurationToProducts < ActiveRecord::Migration[6.1]
  def change
    add_column :products, :duration_in_hours, :integer, default: 0
    add_column :products, :duration_in_minutes, :integer, default: 0
  end
end
