# frozen_string_literal: true

# handles stripe "checkout.session.completed" event
# it handles multiple things :
# - sellsy client creation
# - sellsy invoice creation
# - 360 learning user creation
# - 360 learning user registration

# TODO: should be completely rethought to handle product session and default product
class OrderFulfillment
  def initialize(checkout_session, stripe_event)
    self.checkout_session = checkout_session
    self.stripe_event = stripe_event
  end

  class << self
    def perform(*args)
      new(*args).perform
    end
  end

  attr_accessor :checkout_session, :stripe_event

  def perform
    user = User.find(checkout_session.metadata[:user_id])
    update_account(user.account, stripe_event.data['data']['object']['amount_total'])
    sessions = Session.find(checkout_session.metadata[:session_ids].split(','))
    user.find_or_create_on_360(sessions) unless user.learning_360_id
    create_registrations(sessions, user)
  end

  private

  def update_account(account, amount_received)
    account.total_revenue += amount_received
    account.current_month_revenue += amount_received
    account.save
  end

  def create_registrations(sessions, user)
    now = Time.current
    sessions.each do |session|
      Registration.create_with_360(
        account: user.account,
        user: user,
        session: session
      )
    end
  end
end
