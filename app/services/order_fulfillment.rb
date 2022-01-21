# frozen_string_literal: true

# handles stripe "checkout.session.completed" event
# it handles multiple things :
# - sellsy client creation
# - sellsy invoice creation
# - 360 learning user creation
# - 360 learning user registration

# TODO: should be completely rethought to handle product session and default product
class OrderFulfillment
  def initialize(checkout_session, stripe_event, payment_transaction)
    self.checkout_session = checkout_session
    self.stripe_event = stripe_event
    self.payment_transaction = payment_transaction
  end

  class << self
    def perform(*args)
      new(*args).perform
    end
  end

  attr_accessor :checkout_session, :stripe_event, :payment_transaction

  def perform
    user = find_or_create_customer
    sessions = Session.find(checkout_session.metadata[:session_ids].split(','))
    shop = Shop.find(checkout_session.metadata[:shop_id])
    user_locale = checkout_session.metadata[:user_locale]
    I18n.locale = user_locale
    if user.account.billing_detail.send_invoice_after_checkout
      InvoiceCreationJob.perform_later(
        checkout_session.to_json,
        shop.id,
        user.id,
        user.account.stripe_account['id'],
        payment_transaction.id
      )
    end
    # if user is not first_time buyer
    groups = find_all_group_automations(sessions)
    if user.learning_360_id
      user.add_to_groups_on_360(groups)
    else
      user.find_or_create_on_360(user_locale, groups)
    end
    create_registrations(sessions, user)
  end

  private

  def find_all_group_automations(sessions)
    groups = []
    sessions.each do |session|
      groups << session.all_group_automations
    end
    groups.flatten.uniq
  end

  def find_or_create_customer
    return Customer.find(checkout_session.metadata[:user_id]) if checkout_session.metadata[:user_id]

    c = Customer.new(
      email: checkout_session[:email]
    )
    c.save!(validate: false)
  end

  def create_registrations(sessions, user)
    now = Time.current
    sessions.each do |session|
      Registration.create_with_360(
        account: user.account,
        user: user,
        session: session
      )
      # user should also be added to group if he already had an account on 360Learning
      # and was not added to the group upon creation
    end
  end
end
