class AddSubscriptionRefToOrganizationCredits < ActiveRecord::Migration[7.0]
  def change
    add_reference :organization_credits, :subscription, foreign_key: true, optional: true
  end
end
