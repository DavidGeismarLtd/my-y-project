class InvoiceCreationJob < ApplicationJob
  queue_as :default
  sidekiq_options retry: false

  def perform(payment_transaction_id)
    InvoiceCreationService.call(
      payment_transaction_id
    )
  end
end
