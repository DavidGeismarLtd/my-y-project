module Seed
  class CreateTutorialProductsService < ApplicationService
    attr_accessor :account

    def initialize(account:)
      self.account
    end

    def call
      start_time = Time.now

      products_data.each do |product_data|
        ::Seed::CreateTutorialProductService.perform_later(
          product_data:,
          account_id:,
          openai:,
          sync_stripe:,
          context:,
          industry:,
          language_codes:,
          with_lms_item:
        )
      end

      end_time = Time.now
      Rails.logger.info("Products creation took #{end_time - start_time} seconds")
    end

    def products_data
      account = Account.find(account_id)
      return @products_data if @products_data.present?

      base_file_path = Rails.root.join('app', 'tutorial_data', 'base_products.yml')
      account_file_path = Rails.root.join('app', 'tutorial_data', "#{account.lms_type}_products.yml")

      base_data = YAML.load_file(base_file_path)
      lms_specific_tutorial_data = File.exist?(account_file_path) ? YAML.load_file(account_file_path) : []

      # Merge the base data with the account-specific data
      @products_data = base_data.map.with_index do |base_tutorial_product, index|
        lms_specific_product_data = lms_specific_tutorial_data[index] || {}
        base_tutorial_product.merge(lms_specific_product_data)
      end
    end
  end
end
