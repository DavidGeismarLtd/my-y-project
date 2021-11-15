class InitializeBillingDetails < ActiveRecord::Migration[6.1]
  def change
    Account.find_each do |account|
      unless account.billing_detail
        account.create_billing_detail
      end
    end
  end
end
