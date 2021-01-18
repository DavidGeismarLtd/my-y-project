class OrderFulfillment
  def initialize checkout_session
    self.checkout_session = checkout_session
  end

  class << self
    def perform(*args)
      new(*args).perform
    end
  end

  attr_accessor :checkout_session

  def perform
    charge_data =
      Stripe::PaymentIntent.retrieve(checkout_session.payment_intent)
                           .charges
                           .data[0]
    details = charge_data.billing_details
    user = User.find_by(email: details.email)
    product_id = checkout_session.metadata[:product_ids].split(',')[0]
    order = {
      email: details.email,
      customer_fullname: details.name,
      total_amount_in_cents: checkout_session.amount_total,
      payment_status: checkout_session.payment_status,
      product_id: product_id
    }
    # OrderFulfillmentMailer.confirm(order).deliver_now
    Sellsy::ClientFromUser.perform(user)

    # TODO, create a Sellsy invoice
    # Invoice.create

    user_360 = find_or_create_360_user(user)
    user.update(learning_360_id: user_360._id) if user_360.present?
    now = Time.current
    program = Product.find(product_id).item
    Registration.create_with_360(
      user: user,
      program: program,
      start_date: now,
      end_date: now + Registration.default_duration(program)
    )
  rescue StandardError => e
    Sentry.capture_exception(e)
    raise e
  end

  private

  def find_or_create_360_user(user)
    FindOrCreate360LearningUserService.call(user)
  end
end
# details = Stripe::PaymentIntent.retrieve(@checkout_session.payment_intent).charges.data[0].billing_details
