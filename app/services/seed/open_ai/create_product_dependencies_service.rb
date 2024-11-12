module Seed
  module OpenAi
    class CreateProductDependenciesService < ApplicationService
      attr_accessor :account, :industry, :context, :sync_stripe, :language_codes, :with_lms_item

      DEPENDENCIES = %i[author skill argument category frequently_asked_question testimonial].freeze
      MAX_RETRIES = 3 # Maximum number of recursive calls allowed

      def initialize(account:, industry:, context:, sync_stripe:, sync_paystack:, language_codes:,
                     with_lms_item: false)
        self.account = account
        self.industry = industry
        self.context = context
        self.sync_stripe = sync_stripe
        self.sync_paystack = sync_paystack
        self.language_codes = language_codes
        self.with_lms_item = with_lms_item
      end

      def call
        $redis.set("jobs_counter:#{account.id}", DEPENDENCIES.count - 1)
        DEPENDENCIES.each do |dependency|
          ::Seed::OpenAiFunctionCall::CreateProductDependencyJob.perform_later(
            account_id: account.id,
            industry:,
            context:,
            sync_stripe:,
            sync_paystack:,
            dependency:,
            language_codes:,
            with_lms_item:
          )
        end
      end
    end
  end
end
