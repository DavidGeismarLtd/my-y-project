class OrderFulfillment
  def initialize checkout_session
    self.checkout_session = checkout_session
  end

  class << self
    def perform *args
      new(*args).perform
    end
  end

  private

  attr_accessor :checkout_session

  def perform
    charge_data =
      Stripe::PaymentIntent.retrieve(checkout_session.payment_intent)
                           .charges
                           .data[0]
    details = charge_data.billing_details
    order = {
      email: details.email,
      customer_fullname: details.name,
      total_amount_in_cents: checkout_session.amount_total,
      payment_status: checkout_session.payment_status,
      product_id: checkout_session.metadata.product_id
    }
    OrderFulfillmentMailer.confirm(order).deliver_now
    # TODO, find or create a Client
    client = Sellsy::ClientFromUser.perform(User.find_by(email: details.email))
    # TODO, create a Sellsy invoice
    # TODO, find or create 360Learning account based on email
    # TODO, Subscribe account to training
  end
end


# details = Stripe::PaymentIntent.retrieve(@checkout_session.payment_intent).charges.data[0].billing_details
