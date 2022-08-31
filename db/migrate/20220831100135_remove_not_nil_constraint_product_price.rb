class RemoveNotNilConstraintProductPrice < ActiveRecord::Migration[6.1]
  def change
    change_column_null :products, :price_cents, true
  end
end
