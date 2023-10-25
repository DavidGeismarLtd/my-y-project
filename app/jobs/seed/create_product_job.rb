module Seed
  class CreateProductJob < ApplicationJob
    queue_as :default

    def perform(product_data:, account_id:, openai:, sync_stripe: false, context: nil, industry: nil,
                product_title: nil, language_codes: nil, with_lms_item: false)
      Seed::CreateProductService.call(
        product_data:,
        account_id:,
        openai:,
        sync_stripe:,
        context:,
        industry:,
        product_title:,
        language_codes:,
        with_lms_item:
      )
    end
  end
end
