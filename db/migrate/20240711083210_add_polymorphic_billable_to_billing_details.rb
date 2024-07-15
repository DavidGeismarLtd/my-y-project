class AddPolymorphicBillableToBillingDetails < ActiveRecord::Migration[7.0]
  def change
    add_reference :billing_details, :billable, polymorphic: true, index: true

    BillingDetail.find_each do |billing_detail|
      if billing_detail.organization_id

        billing_detail.update_columns(billable_id: billing_detail.organization_id, billable_type: 'Organization')
      elsif billing_detail.user_id
        billing_detail.update_columns(billable_id: billing_detail.user_id, billable_type: 'User')
      end
    end

    remove_reference :billing_details, :organization, index: true
    remove_reference :billing_details, :user, index: true
  end
end
