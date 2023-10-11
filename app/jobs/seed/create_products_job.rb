module Seed
  class CreateProductsJob < ApplicationJob
    queue_as :default

    def perform(account_id:, sync_stripe:, openai:, context:, industry:)
      Seed::CreateProductsService.call(
        account_id:,
        openai:,
        sync_stripe:,
        context:,
        industry:
      )
    end
  end
end
