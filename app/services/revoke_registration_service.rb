class RevokeRegistrationService < ApplicationService
  def initialize(stripe_subscription_id, stripe_event_id)
    @registration = Registration.find_by(
      stripe_subscription_id: stripe_subscription_id
    )
    @stripe_event = StripeEvent.find(stripe_event_id)
  end

  def call
    @registration.revoke_access!

    @registration.update(
      stripe_revokation_event_id: @stripe_event.id
    )
  end
end

# no group, user is added to the default_group
# groups, user is added to the groups and not the default group
# session or programs can be associated to groups in Yunoo
# a group can also be associated to a product
# in any case on user creation, user should be created in his group
