class AddOrganizationIdToPaymentTransactions < ActiveRecord::Migration[6.1]
  def change
    add_reference :payment_transactions, :organization
    add_reference :registrations, :organization
  end
end
