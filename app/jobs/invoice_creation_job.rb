class InvoiceCreationJob < ApplicationJob
  queue_as :default
  sidekiq_options retry: false

  def perform(checkout_session, shop_id, user_id, stripe_account_id, payment_transaction_id)
    InvoiceCreationService.new(
      checkout_session,
      shop_id,
      user_id,
      stripe_account_id,
      payment_transaction_id
    ).perform
  end
end
