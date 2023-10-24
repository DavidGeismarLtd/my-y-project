module Seed
  class CreateProductsJob < ApplicationJob
    queue_as :default

    def perform(account_id:, sync_stripe:, openai:, context:, industry:, language_codes:, with_lms_item: false)
      Seed::CreateProductsService.call(
        account_id:,
        openai:,
        sync_stripe:,
        context:,
        industry:,
        language_codes:,
        with_lms_item:
      )
    end
  end
end
