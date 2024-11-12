module Seed
  class CreateProductsService < ApplicationService
    attr_accessor :account_id, :sync_stripe, :sync_paystack, :openai, :context, :industry, :language_codes,
                  :with_lms_item, :data_folder

    def initialize(account_id:, language_codes:, sync_stripe: false, sync_paystack: false, openai: false, context: nil, industry: nil,
                   with_lms_item: false, data_folder: 'demo_data')
      self.account_id = account_id
      self.sync_stripe = sync_stripe
      self.sync_paystack = sync_paystack
      self.openai = openai
      self.context = context
      self.industry = industry
      self.language_codes = language_codes
      self.with_lms_item = with_lms_item
      self.data_folder = data_folder
    end

    def call
      start_time = Time.now

      products_data.each do |product_data|
        ::Seed::CreateProductJob.perform_later(
          product_data:,
          account_id:,
          openai:,
          sync_stripe:,
          sync_paystack:,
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

      base_file_path = Rails.root.join('app', data_folder, 'base_products.yml')
      account_file_path = Rails.root.join('app', data_folder, "#{account.lms_type}_products.yml")
      base_data = YAML.load_file(base_file_path)
      account_data = File.exist?(account_file_path) ? YAML.load_file(account_file_path) : []

      # Merge the base data with the account-specific data
      @products_data = base_data.map.with_index do |base_product, index|
        if account_data
          account_product = account_data[index] || {}
          base_product.merge(account_product)
        else
          base_product
        end
      end
    end
  end
end
