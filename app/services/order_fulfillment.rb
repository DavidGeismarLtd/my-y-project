# frozen_string_literal: true

# handles stripe "checkout.session.completed" event
# it handles multiple things :
# - sellsy client creation
# - sellsy invoice creation
# - 360 learning user creation
# - 360 learning user registration

# TODO: should be completely rethought to handle product session and default product
class OrderFulfillment
  def initialize(payment_transaction:, user:)
    @payment_transaction = payment_transaction
    @user = user
  end

  class << self
    def perform(*args)
      new(*args).perform
    end
  end

  def perform
    I18n.locale = user_locale

    if @user.account.billing_detail.send_invoice_after_checkout
      InvoiceCreationJob.perform_later(
        @user.account.stripe_account['id'],
        @payment_transaction.id
      )
    end

    LmsRegistrationJob.perform_later(
      @user.id,
      session_ids,
      @payment_transaction.id,
      user_locale
    )
  end

  def session_ids
    metadata['session_ids']
  end

  def user_locale
    metadata['user_locale']
  end

  def metadata
    @metadata ||= @payment_transaction.stripe_checkout_session['metadata']
  end
end
