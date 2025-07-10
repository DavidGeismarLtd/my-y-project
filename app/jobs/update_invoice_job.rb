class UpdateInvoiceJob < ApplicationJob
  queue_as :default
  sidekiq_options retry: false

  def perform(payment_transaction_id)
    UpdateInvoiceService.call(
      payment_transaction_id
    )
  end
end
