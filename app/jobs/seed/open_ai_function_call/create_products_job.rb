module Seed
  module OpenAiFunctionCall
    class CreateProductsJob < ApplicationJob
      queue_as :default

      def perform(account_id:, context:, industry:, sync_stripe:, language_codes:)
        account = Account.find(account_id)
        Seed::OpenAi::CreateProductsService.call(
          account:,
          context:,
          industry:,
          sync_stripe:,
          language_codes:
        )
      end
    end
  end
end
