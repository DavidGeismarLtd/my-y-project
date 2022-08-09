class InvoiceCreationJob < ApplicationJob
  queue_as :default
  sidekiq_options retry: false

  def perform(stripe_account_id, payment_transaction_id)
    InvoiceCreationService.call(
      stripe_account_id,
      payment_transaction_id
    )
  end
end
