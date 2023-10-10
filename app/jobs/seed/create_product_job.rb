module Seed
  class CreateProductJob < ApplicationJob
    queue_as :default
    sidekiq_options retry: false

    def perform(product_data, account_id, openai, sync_stripe, context, industry)
      CreateProductAndDependenciesService.call(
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
