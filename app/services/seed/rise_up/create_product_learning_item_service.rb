module Seed
  module RiseUp
    class CreateProductLearningItemService < ApplicationService
      attr_accessor :account, :product, :openai, :language_code

      RISE_UP_LANGUAGE_CODES = {
        en: 'en-US',
        fr: 'fr-FR',
        de: 'de-DE',
        es: 'es-ES',
        it: 'it-IT',
        pt: 'pt-PT',
        nl: 'nl-NL',
        pl: 'pl-PL'
      }.freeze
      def initialize(account:, product:, openai:, language_code:)
        self.account = account
        self.product = product
        self.openai = openai
        self.language_code = language_code.to_sym
      end

      def call
        create_training_path
      end

      private

      def openai_client
        @openai_client ||= OpenAI::Client.new(
          access_token: ENV.fetch('OPENAI_API_KEY', nil)
        )
      end

      def rise_up_modules(retry_count = 0)
        return @rise_up_modules if @rise_up_modules.present?

        response = fetch_modules_data_with_openai
        base_rise_up_modules = base_rise_up_modules_data
        @rise_up_modules = if response['error'] || response.nil?
                             base_product_titles
                           elsif response['choices'].first['finish_reason'] == 'function_call'
                             JSON.parse(response['choices'].first['message']['function_call']['arguments'])['rise_up_modules']
                           elsif retry_count < MAX_RETRIES
                             # Check the retry count before making a recursive call
                             rise_up_modules(retry_count + 1)
                           else
                             base_rise_up_modules # Return base_data if maximum retries reached
                           end
      end

      def base_rise_up_modules_data
        return @base_rise_up_modules_data if @base_rise_up_modules_data.present?

        base_file_path = Rails.root.join('app', 'demo_data', 'base_rise_up_modules.yml')

        @base_rise_up_modules_data = YAML.load_file(base_file_path)
      end

      def fetch_modules_data_with_openai(_retry_count = 0)
        openai_client.chat(
          parameters: {
            model: 'gpt-4o-mini', # Update the model name to the latest available
            messages: [
              {
                role: 'system',
                content: 'You are a helpful assistant.'
              },
              {
                role: 'user',
                content: I18n.t(
                  'prompts.function_calling.message_content.rise_up_modules',
                  product_title: product.send("yunoo_title_#{language_code}".to_sym),
                  language_code:,
                  locale: language_code
                )
              }
            ],
            functions: rise_up_modules_function_schema
          }
        )
      end

      def rise_up_modules_function_schema
        depedency_schema = Rails.root.join('app', 'demo_data', 'openai', 'rise_up_modules_schema.yml')
        YAML.load_file(depedency_schema)
      end

      def rise_up_user
        # @rise_up_user ||= @account.lms_client.create_user(
      end

      def create_training_path
        training = @account.lms_client.create_training(
          title: product.send("yunoo_title_#{language_code}".to_sym),
          type: 'partner',
          language: RISE_UP_LANGUAGE_CODES[language_code],
          description: product.send("short_description_#{language_code}".to_sym),
          iduser: 2_881_316,
          eduduration: 400
        )

        rise_up_modules_data = fetch_modules_data_with_openai

        rise_up_modules.each do |rise_up_module|
          @account.lms_client.create_training_module(
            title: rise_up_module[:title],
            type: %w[online physical].sample,
            description: rise_up_module[:description],
            idtraining: training.id
          )
        end
      end
      # # https://api.riseup.ai/apidoc/#api-Trainingpaths-PostTrainingpaths
      # training_path = @account.lms_client.create_training_paths(
      #   iduser: user.id,
      #   title: OpenaiContentGenerationService.call(
      #     prompt: I18n.t('prompts.riseup.training_path.title', locale: @account.default_language.code, context:, industry: ),
      #     language: @account.default_language.code
      #   ),
      #   type: 'partner',
      #   description: OpenaiContentGenerationService.call(
      #     prompt: I18n.t('prompts.riseup.training_path.description', locale: @account.default_language.code, context:, industry: ),
      #     language: @account.default_language.code
      #   ),
      # )
    end
  end
end
