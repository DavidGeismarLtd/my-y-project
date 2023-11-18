class MigrateStripeIdsFromUsersToOrganizatiosn < ActiveRecord::Migration[7.0]
  def change
    OrganizationOwner.find_each do |owner|
      organization = owner.organization
      if organization
        organization.update_columns(stripe_live_customer_id: owner.stripe_live_customer_id, stripe_test_customer_id: owner.stripe_test_customer_id)
      end
    end
  end
end
