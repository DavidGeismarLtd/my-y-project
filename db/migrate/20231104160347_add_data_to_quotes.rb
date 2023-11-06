class AddDataToQuotes < ActiveRecord::Migration[7.0]
  def change
    add_column :quotes, :number, :string
    add_column :quotes, :expires_at, :datetime
    add_column :quotes, :total_cents, :integer
    add_column :quotes, :total_tax_cents, :integer
    add_column :quotes, :total_discount_cents, :integer
    add_column :quotes, :subtotal_cents, :integer
    add_column :quotes, :currency, :string
  end
end
