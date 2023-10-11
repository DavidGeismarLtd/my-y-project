module Seed
  class CreateProductJob < ApplicationJob
    queue_as :default

    def perform(product_data:, account_id:, openai:, sync_stripe: false, context: nil, industry: nil)
      Seed::CreateProductService.call(
        product_data:,
        account_id:,
        openai:,
        sync_stripe:,
        context:,
        industry:
      )
    end
  end
end
