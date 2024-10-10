module Seed
  class CreateDependencyJob < ApplicationJob
    queue_as :default
    sidekiq_options retry: 3 # Only 3 retries

    after_perform do |job|
      # Decrement the counter when a subjob finishes
      $redis.decr("jobs_counter:#{job.arguments.second[:account_id]}")

      # Check if all subjobs are done
      if $redis.get("jobs_counter:#{job.arguments.second[:account_id]}").to_i == 0
        account_id = job.arguments.second[:account_id]
        openai = job.arguments.second[:openai]
        context = job.arguments.second[:context]
        industry = job.arguments.second[:industry]
        sync_stripe = job.arguments.second[:sync_stripe]
        sync_paystack = job.arguments.second[:sync_paystack]
        language_codes = job.arguments.second[:language_codes]
        data_folder = job.arguments.second[:data_folder]
        CreateProductsJob.perform_later(account_id:, openai:, sync_stripe:, sync_paystack:, context:, industry:, language_codes:,
                                        data_folder:)
      end
    end

    def perform(dependency, data:, account_id:, openai:, context:, industry:, sync_stripe:, sync_paystack:, language_codes:,
                with_lms_item: nil, data_folder: 'demo_data')
      "Seed::Create#{dependency.to_s.classify}Service".constantize.call(
        data:,
        account_id:,
        openai:,
        context:,
        industry:,
        sync_stripe:,
        sync_paystack:,
        language_codes:,
        data_folder:
      )
    end
  end
end
