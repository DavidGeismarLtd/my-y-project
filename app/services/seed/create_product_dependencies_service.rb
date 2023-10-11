module Seed
  class CreateProductDependenciesService < ApplicationService
    attr_accessor :product_data, :openai, :sync_stripe, :context, :industry, :account_id

    DEPENDENCIES = %i[skills categories frequently_asked_questions testimonials arguments authors].freeze

    def initialize(account_id:, openai: false, sync_stripe: false, context: nil, industry: nil)
      self.account_id = account_id
      self.openai = openai
      self.sync_stripe = sync_stripe
      self.context = context
      self.industry = industry
    end

    def call
      $redis.set("jobs_counter:#{account_id}", total_unique_dependencies)
      DEPENDENCIES.each do |dependency|
        send("#{dependency}_data").each do |data_item|
          CreateDependencyJob.perform_later(
            dependency.to_s.singularize,
            data: data_item,
            account_id:,
            openai:,
            context:,
            industry:,
            sync_stripe:
          )
        end
      end
    end

    def total_unique_dependencies
      @total_unique_dependencies ||= DEPENDENCIES.sum { |dependency| send("#{dependency}_data").count }
    end

    def fetch_data_from_yaml(key)
      file = Rails.root.join('app', 'demo_data', 'base_products.yml')
      data = YAML.load_file(file)
      items = []

      data.each do |item|
        next unless item[key]

        items.concat(Array(item[key]))
      end

      items.uniq { |item| item['identifier'] }
    end

    DEPENDENCIES.each do |dependency|
      define_method "#{dependency}_data" do
        fetch_data_from_yaml(dependency.to_s)
      end
    end

    # Special case for authors since the unique key is 'email' and not 'identifier'
    def authors_data
      file = Rails.root.join('app', 'demo_data', 'base_products.yml')
      data = YAML.load_file(file)
      authors = []

      data.each do |item|
        authors << item['author'] if item['author']
      end

      authors.uniq { |author| author['email'] }
    end
  end
end
