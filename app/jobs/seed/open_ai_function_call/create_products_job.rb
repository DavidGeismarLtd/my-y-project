module Seed
  module OpenAiFunctionCall
    class CreateProductsJob < ApplicationJob
      queue_as :default

      def perform(account_id:, context:, industry:, sync_payment_processor:, language_codes:, with_lms_item: false)
        account = Account.find(account_id)
        Seed::OpenAi::CreateProductsService.call(
          account:,
          context:,
          industry:,
          sync_payment_processor:,
          language_codes:,
          with_lms_item:
        )
      end
    end
  end
end
