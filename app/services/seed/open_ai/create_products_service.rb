# Seed::OpenAi::CreateProductsService.call(
#   account: Account.last,
#   industry: "automobile",
#   context: "Automobile moderne, connecté, recyclable, électrique",
#   sync_payment_processor: false
# )
module Seed
  module OpenAi
    class CreateProductsService < ApplicationService
      attr_accessor :account, :industry, :context, :sync_payment_processor, :language_codes, :with_lms_item

      MAX_RETRIES = 3 # Maximum number of recursive calls allowed

      def initialize(account:, industry:, context:, sync_payment_processor:, language_codes:, with_lms_item: false)
        self.account = account
        self.industry = industry
        self.context = context
        self.sync_payment_processor = sync_payment_processor
        self.language_codes = language_codes
        self.with_lms_item = with_lms_item
      end

      def call
        product_titles.each_with_index do |product_title, index|
          product_title.symbolize_keys!
          Seed::CreateProductJob.perform_later(
            product_data: products_data[index],
            account_id: account.id,
            openai: true,
            context:,
            industry:,
            sync_payment_processor:,
            product_title:,
            language_codes:,
            with_lms_item:
          )
        end
      end

      private

      def product_titles(retry_count = 0)
        return @product_titles if @product_titles.present?

        response = fetch_titles_for_products
        base_product_titles = base_products_title_data
        results = response.dig('choices', 0, 'message', 'function_call', 'arguments')
        @product_titles = if response['error'] || response.nil?
                            base_product_titles
                          elsif results
                            JSON.parse(results)['product_titles']
                          elsif retry_count < MAX_RETRIES
                            # Check the retry count before making a recursive call
                            product_titles(retry_count + 1)
                          else
                            base_product_titles # Return base_data if maximum retries reached
                          end
      end

      def base_products_title_data
        products_data.map do |product|
          {
            yunoo_title_en: language_codes.include?(:en) ? product[:yunoo_title_en] : nil,
            yunoo_title_fr: language_codes.include?(:fr) ? product[:yunoo_title_fr] : nil
          }
        end
      end

      def fetch_titles_for_products(_retry_count = 0)
        openai_client.chat(
          parameters: {
            model: 'gpt-4o-mini',
            function_call: { name: 'create_products' },
            messages: [
              {
                role: 'system',
                content: 'You are a helpful assistant.'
              },
              {
                role: 'user',
                content: open_ai_prompt
              }
            ],
            functions: product_titles_function_schema
          }
        )
      end

      def open_ai_prompt
        I18n.t(
          'prompts.function_calling.message_content.product_titles',
          industry:,
          context:,
          language_codes: language_codes.join(', '),
          locale: :en
        )
      end

      def products_data
        return @products_data if @products_data.present?

        base_file_path = Rails.root.join('app', 'demo_data', 'base_products.yml')
        account_file_path = Rails.root.join('app', 'demo_data', "#{account.lms_type}_products.yml")

        base_data = YAML.load_file(base_file_path)
        account_data = File.exist?(account_file_path) ? YAML.load_file(account_file_path) : []

        # Merge the base data with the account-specific data
        @products_data = base_data.map.with_index do |base_product, index|
          account_product = account_data[index] || {}
          base_product.merge(account_product)
        end
      end

      def product_titles_function_schema
        depedency_schema = Rails.root.join('app', 'demo_data', 'openai', 'product_title_schema.yml')
        function_schemas = YAML.load_file(depedency_schema)
        return function_schemas if language_codes.empty?

        # Clear the existing required fields
        function_schemas.each do |function_schema|
          function_schema['parameters']['properties']['product_titles']['items']['required'] = []
          # Dynamically add required fields based on language codes and field mapping
          language_codes.each do |lang_code|
            function_schema['parameters']['properties']['product_titles']['items']['required'] << "yunoo_title_#{lang_code}"
          end
        end
        function_schemas
      end

      def dependency_schema(dependency)
        depedency_schema = Rails.root.join('app', 'demo_data', 'openai', "#{dependency}_schema.yml")
        function_schema = YAML.load_file(depedency_schema)

        return function_schema if openai_schema_fields.empty?

        # Clear the existing required fields
        function_schema['parameters']['properties'][dependency.to_s.pluralize]['items']['required'] = []
        # Dynamically add required fields based on language codes and field mapping
        language_codes.each do |lang_code|
          FIELD_MAPPING[dependency].each do |field|
            function_schema['parameters']['properties']['testimonials']['items']['required'] << "#{field}_#{lang_code}"
          end
        end

        function_schema
      end

      def openai_client
        @openai_client ||= OpenAI::Client.new(
          access_token: ENV.fetch('OPENAI_API_KEY', nil)
        )
      end
    end
  end
end
