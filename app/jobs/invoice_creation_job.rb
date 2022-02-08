class InvoiceCreationJob < ApplicationJob
  queue_as :default
  sidekiq_options retry: false

  def perform(stripe_account_id, payment_transaction_id)
    InvoiceCreationService.new(
      stripe_account_id,
      payment_transaction_id
    ).perform
  end
end
