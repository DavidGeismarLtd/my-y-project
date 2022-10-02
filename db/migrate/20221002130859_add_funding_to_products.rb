class AddFundingToProducts < ActiveRecord::Migration[6.1]
  def change
    add_column :products, :funding, :string, default: nil
  end
end
