# app/services/learning_management_systems/rise_up/publication_status_builder.rb
module LearningManagementSystems
  module RiseUp
    class PublicationStatusBuilder
      REQUIRED_KEYS = %w[headline yunoo_title short_description description].freeze

      attr_reader :ru_object, :account

      def initialize(ru_object, account)
        @ru_object = ru_object
        @account = account
      end

      def build
        product_attrs = ProductAttributesBuilder.new(ru_object, account).build
        account.available_languages_codes.each_with_object({}) do |locale, status|
          published = REQUIRED_KEYS.all? do |key|
            product_attrs["#{key}_#{locale}"].present?
          end
          status[locale] = published
        end
      end
    end
  end
end
