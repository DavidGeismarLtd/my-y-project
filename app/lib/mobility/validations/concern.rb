module Mobility
  module Validations
    # Mobility validations concern module.
    module Concern
      extend ActiveSupport::Concern

      private

      # This validation will perform a validation round against each mobility locales and add
      # errors for mobility attributes names.
      def validates_mobility_attributes
        # Only validates mobility attributes from the admin locale.
        return unless Mobility.locale.to_sym == I18n.locale.to_sym

        mobility_errors = mobility_errors_for_attributes(self.class.mobility_attributes)

        # Add translated attributes errors back to the object.
        mobility_errors.each do |attribute, attribute_errors|
          attribute_errors[:messages].zip(attribute_errors[:details]).each do |attribute_error|
            errors.add(attribute,
                       attribute_error.second.delete(:error),
                       message: attribute_error.first, **attribute_error.second)
          end
        end
      end

      # Return all translated attributes with errors for the given locales, including their error
      # messages.
      def mobility_errors_for_attributes(attribute_names)
        {}.tap do |mobility_errors|
          locales = mobility_accessors_locales(attribute_names)
          additional_locales = locales - [I18n.locale.to_sym]
          raise unless locales.include?(I18n.locale.to_sym)

          return mobility_errors.merge!(mobility_errors_for_locale(attribute_names, I18n.locale.to_sym))
        end
      end

      # Return all translated attributes with errors for the given locale, including their error
      # messages.
      def mobility_errors_for_locale(attribute_names, locale)
        {}.tap do |mobility_errors|
          attribute_names.each do |attribute|
            messages = errors.messages[attribute.to_sym]
            next unless mobility_accessors_locales_for(attribute).include?(locale) &&
                        messages.present?

            mobility_errors["#{attribute}_#{locale.to_s.underscore}".to_sym] = {
              messages: messages,
              details: errors.details[attribute.to_sym]
            }
            errors.delete(attribute.to_sym)
          end
        end
      end

      # Define which locales to validate against all translated attribute.
      def mobility_accessors_locales(attribute_names)
        locales = []
        attribute_names.each { |attribute| locales |= mobility_accessors_locales_for(attribute) }
        locales
      end

      # Define which locales to validate against for a single translated attribute.
      def mobility_accessors_locales_for(attribute)
        locales = if try("mobility_accessors_locales_#{attribute}").respond_to?(:call)
                    try("mobility_accessors_locales_#{attribute}").call(self)
                  else
                    try("mobility_accessors_locales_#{attribute}")
                  end
        locales || []
      end
    end
  end
end
