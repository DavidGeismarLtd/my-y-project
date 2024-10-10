module Seed
  class CreateProductDependenciesService < ApplicationService
    attr_accessor :product_data, :openai, :sync_stripe, :sync_paystack, :context, :industry, :account_id, :language_codes,
                  :with_lms_item, :data_folder

    DEPENDENCIES = %i[skills categories frequently_asked_questions testimonials arguments authors].freeze

    def initialize(account_id:, language_codes:, openai: false, sync_stripe: false, sync_paystack: false, context: nil, industry: nil,
                   with_lms_item: false, data_folder: 'demo_data')
      self.account_id = account_id
      self.openai = openai
      self.sync_stripe = sync_stripe
      self.sync_paystack = sync_paystack
      self.context = context
      self.industry = industry
      self.with_lms_item = with_lms_item
      self.language_codes = language_codes
      self.data_folder = data_folder
    end

    def call
      $redis.set("jobs_counter:#{account_id}", total_unique_dependencies)
      DEPENDENCIES.each do |dependency|
        # log what dependency is being created
        Rails.logger.info("Creating #{dependency} for account_id: #{account_id}")
        fetch_data_from_yaml(dependency).each do |data_item|
          # log data item being created
          Rails.logger.info("Creating #{dependency} for account_id: #{account_id} with data: #{data_item}")
          CreateDependencyJob.perform_later(
            dependency.to_s.singularize,
            data: data_item,
            account_id:,
            openai:,
            context:,
            industry:,
            sync_stripe:,
            sync_paystack:,
            language_codes:,
            with_lms_item:,
            data_folder:
          )
        end
      end
    end

    def total_unique_dependencies
      @total_unique_dependencies ||= DEPENDENCIES.sum { |dependency| fetch_data_from_yaml(dependency).count }
    end

    def fetch_data_from_yaml(key)
      file = Rails.root.join('app', data_folder, "#{key}.yml")
      YAML.load_file(file)
    end
  end
end
