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

    LmsUserCreationService.new(
      user_id: @user.id,
      session_ids: session_ids,
      group_ids: group_ids,
      user_locale: @user_locale
    ).perform

    HandleProductsService.new(
      product_ids: product_ids,
      user_id: @user.id,
      payment_transaction_id: @payment_transaction.id
    ).perform
  end

  def group_ids
    stripe_metadata['group_ids']
  end

  def product_ids
    stripe_metadata['product_ids']
  end

  def user_locale
    stripe_metadata['user_locale']
  end

  def session_ids
    stripe_metadata['session_ids']
  end

  def stripe_metadata
    @stripe_metadata ||= @payment_transaction.stripe_checkout_session['metadata']
  end
end
