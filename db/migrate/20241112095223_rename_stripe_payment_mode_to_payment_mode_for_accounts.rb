class RenameStripePaymentModeToPaymentModeForAccounts < ActiveRecord::Migration[7.0]
  def change
    rename_column :accounts, :stripe_payment_mode, :payment_mode
  end
end
