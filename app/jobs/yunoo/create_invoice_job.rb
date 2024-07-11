module Yunoo
  class CreateInvoiceJob < ApplicationJob
    queue_as :default
    sidekiq_options retry: false

    def perform(payment_transaction_id)
      ::Yunoo::CreateInvoiceService.call(
        payment_transaction_id
      )
    end
  end
end
