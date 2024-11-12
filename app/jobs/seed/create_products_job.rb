module Seed
  class CreateProductsJob < ApplicationJob
    queue_as :default

    def perform(account_id:, sync_stripe:, sync_paystack:, openai:, context:, industry:, language_codes:, with_lms_item: false,
                data_folder: 'demo_data')
      Seed::CreateProductsService.call(
        account_id:,
        openai:,
        sync_stripe:,
        sync_paystack:,
        context:,
        industry:,
        language_codes:,
        with_lms_item:,
        data_folder:
      )
    end
  end
end
