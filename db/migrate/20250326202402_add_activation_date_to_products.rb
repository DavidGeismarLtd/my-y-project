class AddActivationDateToProducts < ActiveRecord::Migration[7.0]
  def change
    add_column :products, :activation_date, :datetime
  end
end
