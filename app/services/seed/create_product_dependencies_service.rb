module Seed
  class CreateProductDependenciesService < ApplicationService
    attr_accessor :product_data, :openai, :sync_stripe, :context, :industry, :account_id, :language_codes,
                  :with_lms_item

    DEPENDENCIES = %i[skills categories frequently_asked_questions testimonials arguments authors].freeze

    def initialize(account_id:, language_codes:, openai: false, sync_stripe: false, context: nil, industry: nil,
                   with_lms_item: false)
      self.account_id = account_id
      self.openai = openai
      self.sync_stripe = sync_stripe
      self.context = context
      self.industry = industry
      self.with_lms_item = with_lms_item
      self.language_codes = language_codes
    end

    def call
      $redis.set("jobs_counter:#{account_id}", total_unique_dependencies)
      DEPENDENCIES.each do |dependency|
        fetch_data_from_yaml(dependency).each do |data_item|
          CreateDependencyJob.perform_later(
            dependency.to_s.singularize,
            data: data_item,
            account_id:,
            openai:,
            context:,
            industry:,
            sync_stripe:,
            language_codes:,
            with_lms_item:
          )
        end
      end
    end

    def total_unique_dependencies
      @total_unique_dependencies ||= DEPENDENCIES.sum { |dependency| fetch_data_from_yaml(dependency).count }
    end

    def fetch_data_from_yaml(key)
      file = Rails.root.join('app', 'demo_data', "#{key}.yml")
      YAML.load_file(file)
    end
  end
end
