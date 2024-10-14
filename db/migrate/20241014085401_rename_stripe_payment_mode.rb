class RenameStripePaymentMode < ActiveRecord::Migration[7.0]
  def change
    rename_column :accounts, :payment_mode, :payment_mode
  end
end
