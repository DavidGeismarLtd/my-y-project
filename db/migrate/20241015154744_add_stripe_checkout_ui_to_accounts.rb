class AddStripeCheckoutUiToAccounts < ActiveRecord::Migration[7.0]
  def change
    add_column :accounts, :stripe_checkout_ui_mode, :string, default: "hosted_page"
  end
end
