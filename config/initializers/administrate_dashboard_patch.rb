# lib/administrate/base_dashboard_patch.rb
require "administrate/base_dashboard"

module Administrate
  module BaseDashboardPatch
    extend ActiveSupport::Concern

    included do
      def permitted_attributes(action = nil)
        attributes = form_attributes(action)

        if attributes.is_a?(Hash)
          attributes = deep_flatten(attributes.values)
        end
        attributes.map do |attr|
          attribute_types[attr].permitted_attribute(
            attr,
            resource_class: self.class.model,
            action: action,
          )
        end.uniq
      end

      private

      def deep_flatten(values)
        values.flat_map do |value|
          if value.is_a?(Hash)
            deep_flatten(value.values)
          elsif value.is_a?(Array)
            deep_flatten(value)
          else
            value
          end
        end
      end
    end
  end
end

# Initializer to apply patch:
Rails.application.config.to_prepare do
  Administrate::BaseDashboard.include Administrate::BaseDashboardPatch
end
