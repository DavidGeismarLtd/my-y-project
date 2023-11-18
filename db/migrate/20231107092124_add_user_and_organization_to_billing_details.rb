class AddUserAndOrganizationToBillingDetails < ActiveRecord::Migration[7.0]
  def change
    add_reference :billing_details, :user, null: true, foreign_key: true
    add_reference :billing_details, :organization, null: true, foreign_key: true
  end
end
