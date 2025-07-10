module Yunoo
  class CreateInvoiceFromPaymentTransactionJob < ApplicationJob
    queue_as :default
    sidekiq_options retry: false

    def perform(payment_transaction_id)
      Yunoo::CreateInvoiceFromPaymentTransactionService.call(
        payment_transaction_id
      )
    end
  end
end
