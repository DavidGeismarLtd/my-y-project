class AddPolymorphicBillableToBillingDetails < ActiveRecord::Migration[7.0]
  def change
    add_reference :billing_details, :billable, polymorphic: true, index: true
    remove_reference :billing_details, :organization, index: true
    remove_reference :billing_details, :user, index: true
  end
end
