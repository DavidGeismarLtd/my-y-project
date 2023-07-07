class RenameStripeCheckoutMode < ActiveRecord::Migration[7.0]
  def change
    rename_column :products, :acquisition_mode, :acquisition_mode
  end
end
