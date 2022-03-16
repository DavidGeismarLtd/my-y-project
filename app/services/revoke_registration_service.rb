class RevokeRegistrationService < ApplicationService
  def initialize(_stripe_subscription_id)
    @registration = Registration.find_by(
      stripe_subscription_id: payload_object['id']
    )
  end

  def call
    @registration.revoke_access!

    @registration.update(
      stripe_cancellation_event: payload_object
    )
  end
end

# no group, user is added to the default_group
# groups, user is added to the groups and not the default group
# session or programs can be associated to groups in Yunoo
# a group can also be associated to a product
# in any case on user creation, user should be created in his group
