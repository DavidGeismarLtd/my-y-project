module Seed
  module OpenAi
    class CreateProductDependenciesService < ApplicationService
      attr_accessor :account, :industry, :context, :sync_stripe

      DEPENDENCIES = %i[author skill argument category frequently_asked_question testimonial].freeze
      MAX_RETRIES = 3 # Maximum number of recursive calls allowed

      def initialize(account:, industry:, context:, sync_stripe:)
        self.account = account
        self.industry = industry
        self.context = context
        self.sync_stripe = sync_stripe
      end

      def call
        $redis.set("jobs_counter:#{account.id}", DEPENDENCIES.count - 1)
        DEPENDENCIES.each do |dependency|
          ::Seed::OpenAiFunctionCall::CreateProductDependencyJob.perform_later(
            account_id: account.id,
            industry:,
            context:,
            sync_stripe: false,
            dependency:
          )
        end
      end
    end
  end
end
