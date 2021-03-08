# frozen_string_literal: true

# handles stripe "checkout.session.completed" event
# it handles multiple things :
# - sellsy client creation
# - sellsy invoice creation
# - 360 learning user creation
# - 360 learning user registration

# TODO: should be completely rethought to handle product session and default product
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
    user = User.find_or_create_by!(email: checkout_session.customer_details.email)
    products = Product.find(checkout_session.metadata[:product_ids].split(','))
    session = Session.find(checkout_session.metadata[:session_id]) if checkout_session.metadata[:session_id]
    # TODO, add idempotency
    user_360 = find_or_create_360_user(user)
    user.update(learning_360_id: user_360._id) if user_360.present?
    create_registrations(products, user, session)
  rescue StandardError => e
    Sentry.capture_exception(e)
    raise e
  end

  private

  def create_registrations(products, user, session = nil)
    now = Time.current
    products.each do |product|
      item = product.item
      session ||= product.item.is_a?(Program) ? item.open_for_registrations_session : item
      Registration.create_with_360(
        user: user,
        session: session
      )
    end
  end

  def find_or_create_360_user(user)
    FindOrCreate360LearningUserService.call(user)
  end
end
