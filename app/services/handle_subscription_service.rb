class HandleSubscriptionService
  def initialize(product_ids:, user_id:, payment_transaction_id:); end

  def perform
    Stripe::Subscription.list(status: 'canceled').each do |subscription|
      # find_associated registration
      registration = Registration.where(
        product_id: subscription['metadata']['product_id'],
        user: Customer.find_by(stripe_customer_id: subscription.customer)
      )

      registration.mark_as_canceled!
      # remove
    end
  end

  private

  def deactivation_date(product)
    (Date.today + product.user_deactivation_period_in_days.days).strftime('%Y-%m-%d')
  end
end

# no group, user is added to the default_group
# groups, user is added to the groups and not the default group
# session or programs can be associated to groups in Yunoo
# a group can also be associated to a product
# in any case on user creation, user should be created in his group
