class AddToProductsStripeCheckoutMode < ActiveRecord::Migration[6.1]
  def change
    add_column :products, :acquisition_mode, :string, default: 'payment'
  end
end
