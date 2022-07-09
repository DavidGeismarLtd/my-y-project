module Mobility
  module Validations
    class UnsupportedLocale < StandardError; end

    # Mobility validations concern module.
    module Concern
      extend ActiveSupport::Concern

      private

      # This validation will perform a validation round against each mobility locales and add
      # errors for mobility attributes names.
      def validates_mobility_attributes
        raise ::Mobility::Validations::UnsupportedLocale unless supported_locales.include?(I18n.locale.to_s)

        # Only validates mobility attributes from the admin locale.
        # doesnt perform validation
        # perform validation in the current selected locale
        # return unless Mobility.locale.to_sym == I18n.locale.to_sym

        mobility_errors = mobility_errors_for_locale(
          self.class.mobility_attributes,
          I18n.locale.to_sym
        )
        # Add translated attributes errors back to the object.
        mobility_errors.each do |attribute, attribute_errors|
          attribute_errors[:messages].zip(attribute_errors[:details]).each do |attribute_error|
            errors.add(attribute,
                       attribute_error.second.delete(:error),
                       message: attribute_error.first, **attribute_error.second)
          end
        end
      end

      def supported_locales
        @supported_locales ||= ActsAsTenant.current_tenant.languages.pluck(:code)
      end

      # Return all translated attributes with errors for the given locale, including their error
      # messages.
      def mobility_errors_for_locale(attribute_names, locale)
        mobility_errors = {}
        attribute_names.each do |attribute|
          binding.pry
          messages = errors.messages[attribute.to_sym]

          mobility_errors["#{attribute}_#{locale.to_s.underscore}".to_sym] = {
            messages: messages,
            details: errors.details[attribute.to_sym]
          }
          errors.delete(attribute.to_sym)
        end
      end
    end
  end
end
