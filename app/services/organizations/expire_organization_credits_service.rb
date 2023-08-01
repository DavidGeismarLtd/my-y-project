module Organizations
  class ExpireOrganizationCreditsService < ApplicationService
    attr_accessor(
      :organization_id,
      :product_id,
      :quantity,
      :account,
      :subscription
    )

    # products_learning_items [{product_id:, learning_item_global_id, quantity:}]
    def initialize(account:, organization_id:, product_id:, subscription:, quantity: 0)
      self.account = account
      self.organization_id = organization_id
      self.product_id = product_id
      self.quantity = quantity
      self.subscription = subscription
      super()
    end

    def call
      if valid_credits.count >= quantity
        valid_credits.first(quantity).each(&:expire!)
      else
        remainder_to_expire = quantity - valid_credits.count
        valid_credits.each(&:expire!) if valid_credits.count.positive?

        ForcedRevokationLink.create!(
          subscription_id: subscription.id,
          organization_id:,
          product_id:,
          required_revokation_count: remainder_to_expire,
          forced_revokation_date:,
          account:
        )
        # revoke_registrations!(remainder_to_expire)
      end
    end

    private

    def forced_revokation_date
      ::Subscriptions::FetchExpirationDateService.call(account:, subscription:)
    end

    def revoke_registrations!(remainder_to_expire)
      Registration.where(
        product_id:,
        organization_id:
      ).access_status_granted.first(remainder_to_expire).each(&:revoke_access!)
    end

    def valid_credits
      @valid_credits ||= OrganizationCredit.status_valid.where(
        organization_id:,
        product_id:
      )
    end
  end
end
