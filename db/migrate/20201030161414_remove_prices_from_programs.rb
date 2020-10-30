class RemovePricesFromPrograms < ActiveRecord::Migration[6.0]
  def change
    remove_column :programs, :price_in_cents, :integer
  end
end
