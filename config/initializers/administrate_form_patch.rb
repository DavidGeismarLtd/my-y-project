
module Administrate
  module Page
    class Form < Page::Base
      def attributes(action = nil)
        attributes = dashboard.form_attributes(action)
      
        if attributes.is_a? Array
          attributes = { "" => attributes }
        end
      
        deep_transform_values(attributes) do |attrs|
          attrs.map do |attribute|
            attribute_field(dashboard, resource, attribute, :form)
          end
        end
      end
      
      private
      
      def deep_transform_values(hash, &block)
        hash.transform_values do |value|
          if value.is_a?(Hash)
            deep_transform_values(value, &block) # Recursively transform nested hashes
          else
            yield(value) # Apply the provided transformation block
          end
        end
      end
    end
  end
end
