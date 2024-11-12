# Seed::OpenAi::CreateProductDependencyService.call(
#   account: Account.last,
#   industry: "automobile",
#   context: "Automobile moderne, connecté, recyclable, électrique",
#   dependency: :skill,
#   sync_stripe: false,
#   language_codes: ["fr"],
#   with_lms_item: false
# )
module Seed
  module OpenAi
    class CreateProductDependencyService < ApplicationService
      attr_accessor :account, :industry, :context, :dependency, :sync_stripe, :sync_paystack, :language_codes,
                    :with_lms_item

      MAX_RETRIES = 3 # Maximum number of recursive calls allowed
      FIELD_MAPPING = {
        testimonial: %w[learner_title content],
        skill: %w[yunoo_name],
        category: %w[name description],
        frequently_asked_question: %w[yunoo_title content],
        argument: %w[description],
        author: %w[bio headline]
        # Add more mappings as needed
      }

      def initialize(account:, industry:, context:, dependency:, sync_stripe:, sync_paystack:, language_codes:,
                     with_lms_item: false)
        self.account = account
        self.industry = industry
        self.context = context
        self.dependency = dependency
        self.sync_stripe = sync_stripe
        self.sync_paystack = sync_paystack
        self.language_codes = language_codes
        self.with_lms_item = with_lms_item
      end

      def call
        fetch_data_from_openai(0)
      end

      private

      def fetch_data_from_openai(retry_count = 0)
        response = fetch_data_for_dependency
        process_openai_data(response, retry_count)
      rescue JSON::ParserError => e
        handle_json_parser_error(e, response, retry_count)
      end

      def process_openai_data(response, retry_count)
        results = extract_results(response, retry_count)
        results.each_with_index do |data, index|
          process_individual_result(data, index, response)
        end
      end

      def extract_results(response, retry_count)
        if response['error'] || response.nil?
          base_dependency_data
        elsif (results = response.dig('choices', 0, 'message', 'function_call', 'arguments'))
          JSON.parse(results)[dependency.to_s.pluralize]
        elsif retry_count < MAX_RETRIES
          log_retry_message(retry_count)
          fetch_data_from_openai(retry_count + 1)
        else
          log_max_retries_message
          base_dependency_data
        end
      end

      def process_individual_result(data, index, response)
        if data.nil?
          handle_nil_data(response)
        else
          process_and_execute_service(data, index, response)
        end
      end

      def process_and_execute_service(data, index, _response)
        data.symbolize_keys!
        base_data = base_dependency_data[index]&.symbolize_keys

        if base_data
          execute_service(base_data.merge!(data))
        else
          handle_nil_base_data(index)
        end
      end

      def execute_service(data)
        "Seed::Create#{dependency.to_s.classify}Service".constantize.call(
          data:,
          openai: false,
          shutterstock: true,
          sync_stripe:, sync_paystack:,
          context:,
          industry:,
          account_id: account.id,
          language_codes:
        )
      end

      def handle_nil_data(response)
        log_message("Data is nil for #{dependency}")
        Sentry.capture_message("Data is nil for #{dependency}") do |scope|
          scope.set_extras(open_ai_response: response, base_data:)
        end
      end

      def handle_nil_base_data(index)
        log_message("Base data is nil for #{dependency} at index : #{index}")
        Sentry.capture_message("Base data is nil for #{dependency} at index : #{index}")
      end

      def log_retry_message(retry_count)
        log_message("Retrying #{retry_count}/#{MAX_RETRIES} for #{dependency}")
      end

      def log_max_retries_message
        log_message("Maximum retries reached for #{dependency}")
      end

      def log_message(message)
        Rails.logger.info('-----------------------------------------------------------------------')
        Rails.logger.info(message)
      end

      def handle_json_parser_error(e, response, retry_count)
        if retry_count < MAX_RETRIES
          log_retry_message(retry_count)
          sleep(1) # Optional: sleep to back off before retrying
          fetch_data_from_openai(retry_count + 1)
        else
          log_max_retries_message
          # log response
          Rails.logger.info(response)
          # send error with response to sentry
          Sentry.capture_exception(e, extra: { response: })
          raise e
        end
      end

      def fetch_data_for_dependency
        execute_with_retries { request_openai_data }
      end

      def execute_with_retries
        retries = 0
        begin
          yield
        rescue Faraday::TimeoutError => e
          retries += 1
          retry if retries <= MAX_RETRIES
          handle_timeout_error(e)
        end
      end

      def handle_timeout_error(error)
        Rails.logger.error("Timeout Error: Maximum retries reached. Error: #{error.message}")
        raise error
      end

      def request_openai_data
        openai_client.chat(
          parameters: {
            model: 'gpt-4', # Update the model name to the latest available
            function_call: { name: "create_#{dependency.to_s.pluralize}" },
            messages: [
              {
                role: 'system',
                content: 'You are a helpful assistant.'
              },
              {
                role: 'user',
                content: openai_prompt
              }
            ],
            functions: dependency_schema
          }
        )
      end

      def openai_prompt
        I18n.t("prompts.function_calling.message_content.#{dependency.to_s.pluralize}", industry:, language_codes: language_codes.join(', '),
                                                                                        context:, locale: :en)
      end

      def base_dependency_data
        file = Rails.root.join('app', 'demo_data', "#{dependency.to_s.pluralize}.yml")
        YAML.load_file(file)
      end

      def openai_client
        @openai_client ||= OpenAI::Client.new(
          access_token: ENV.fetch('OPENAI_API_KEY', nil)
        )
      end

      def dependency_schema
        depedency_schema = Rails.root.join('app', 'demo_data', 'openai', "#{dependency}_schema.yml")
        function_schemas = YAML.load_file(depedency_schema)
        return function_schemas unless FIELD_MAPPING[dependency.to_sym]

        # Clear the existing required fields
        function_schemas.each do |function_schema|
          function_schema['parameters']['properties'][dependency.to_s.pluralize]['items']['required'] = []
          # Dynamically add required fields based on language codes and field mapping
          language_codes.each do |lang_code|
            FIELD_MAPPING[dependency.to_sym].each do |field|
              function_schema['parameters']['properties'][dependency.to_s.pluralize]['items']['required'] << "#{field}_#{lang_code}"
            end
          end
        end
        function_schemas
      end
    end
  end
end
# bundle exec rake accounts:create_demo_account\["maikersinsddtituter","davidgeismar@yunoo.io","false","fr","","EUR","","rise_up","true","true","nil","https://maikersinstitute.com/wp-content/uploads/2023/09/Design-sans-titre-2-e1695256881243.png","true","Des formations pratiques collaboratives et sur-mesure sur l'IA générative","Education"\]
