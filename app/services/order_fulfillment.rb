# frozen_string_literal: true

# handles stripe "checkout.session.completed" event
# it handles multiple things :
# - sellsy client creation
# - sellsy invoice creation
# - 360 learning user creation
# - 360 learning user registration
class OrderFulfillment
  def initialize(checkout_session)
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
    email = details.email
    user = User.find_by!(email: email)
    products = Product.find(checkout_session.metadata[:product_ids].split(','))

    # order = {
    #   email: email,
    #   customer_fullname: details.name,
    #   total_amount_in_cents: checkout_session.amount_total,
    #   payment_status: checkout_session.payment_status,
    #   product_id: product_id
    # }
    # OrderFulfillmentMailer.confirm(order).deliver_now
    Sellsy::ClientFromUser.perform(user)

    # TODO, add idempotency

    create_sellsy_invoice(user, products)

    user_360 = find_or_create_360_user(user)
    user.update(learning_360_id: user_360._id) if user_360.present?
    create_registrations(products, user)
  rescue StandardError => e
    Sentry.capture_exception(e)
    raise e
  end

  private

  def create_sellsy_invoice(user, products)
    Invoice.create_with_sellsy!(
      user: user,
      amount: products.sum(&:price_in_euros),
      row_params: products.map do |product|
        {
          'row_type' => 'item',
          'row_linkedid' => product.sellsy_catalog_item_id,
          'row_name' => product.item.title,
          'row_notes' => product.item.headline,
          'row_taxid' => ENV.fetch('SELLSY_DEFAULT_TAX_ID'),
          'row_unit' => 'forfaitaire',
          'row_unitAmount' => product.price_in_euros,
          'row_qt' => 1 # this is an assumption that the quantity will be one for all products
        }
      end
    )
  end

  def create_registrations(products, user)
    now = Time.current
    products.each do |product|
      program = product.item
      Registration.create_with_360(
        user: user,
        program: program,
        session: program.open_for_registrations_session,
        start_date: now,
        end_date: now + Registration.default_duration(product.item)
      )
    end
  end

  def find_or_create_360_user(user)
    FindOrCreate360LearningUserService.call(user)
  end
end
