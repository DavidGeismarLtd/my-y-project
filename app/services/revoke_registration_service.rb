class RevokeRegistrationService < ApplicationService
  def initialize(stripe_subscription_id, stripe_event_id)
    @stripe_subscription_id = stripe_subscription_id

    @stripe_event_id = stripe_event_id
  end

  def call
    if b2c_registration
      b2c_registration.revoke_access!

      b2c_registration.update(
        stripe_revokation_event_id: stripe_event.id
      )
    end

    binding.pry
    if b2b_registrations.present?
      b2b_registrations.each do |b2b_registration|
        b2b_registration.revoke_access!
        b2b_registration.update(
          stripe_revokation_event_id: stripe_event.id
        )
        PaymentRegistration.find_by(
          "stripe_checkout_session ->> 'subscription' = '#{@stripe_subscription_id}'"
        ).organization_credits.update_all(
          status: 'used',
          revoked_at: Time.now
        )
      end
    end
  end

  private

  def b2c_registration
    @b2c_registration ||= Registration.find_by(
      stripe_subscription_id: @stripe_subscription_id
    )
  end

  def b2b_registrations
    @b2b_registrations ||= Registration
                           .joins(organization_credit: :payment_transaction)
                           .where(
                             "payment_transactions.stripe_checkout_session ->> 'subscription' = '#{@stripe_subscription_id}'"
                           )
  end

  def stripe_event
    @stripe_event ||= StripeEvent.find(@stripe_event_id)
  end
end

# no group, user is added to the default_group
# groups, user is added to the groups and not the default group
# session or programs can be associated to groups in Yunoo
# a group can also be associated to a product
# in any case on user creation, user should be created in his group
