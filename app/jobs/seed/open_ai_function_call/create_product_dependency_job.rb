module Seed
  module OpenAiFunctionCall
    class CreateProductDependencyJob < ApplicationJob
      queue_as :default

      after_perform do |job|
        # Decrement the counter when a subjob finishes
        $redis.decr("jobs_counter:#{job.arguments.first[:account_id]}")

        # Check if all subjobs are done
        if $redis.get("jobs_counter:#{job.arguments.first[:account_id]}").to_i == 0
          account_id = job.arguments.first[:account_id]
          context = job.arguments.first[:context]
          industry = job.arguments.first[:industry]
          sync_stripe = job.arguments.first[:sync_stripe]
          language_codes = job.arguments.first[:language_codes]
          with_lms_item = job.arguments.first[:with_lms_item]

          ::Seed::OpenAiFunctionCall::CreateProductsJob.perform_later(account_id:, sync_stripe:, context:, industry:,
                                                                      language_codes:, with_lms_item:)
        end
      end

      def perform(dependency:, account_id:, context:, industry:, sync_stripe:, sync_paystack:, language_codes:,
                  with_lms_item: false)
        account = Account.find(account_id)
        Seed::OpenAi::CreateProductDependencyService.call(
          dependency:,
          account:,
          context:,
          industry:,
          sync_stripe:,
          sync_paystack:,
          language_codes:,
          with_lms_item:
        )
      end
    end
  end
end
