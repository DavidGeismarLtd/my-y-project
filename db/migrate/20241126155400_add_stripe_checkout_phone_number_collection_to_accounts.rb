class AddStripeCheckoutPhoneNumberCollectionToAccounts < ActiveRecord::Migration[7.0]
  def change
    add_column :accounts, :stripe_checkout_phone_number_collection, :boolean, default: false
  end
end
