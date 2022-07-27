# frozen_string_literal: true

module Admin
  module NavigationHelper
    SIDEBAR_ONLY_SUPER_ADMIN = %w[accounts].freeze

    def show_has_many_new_button?(field)
      classified_attr = field.attribute.to_s.singularize.classify
      return false unless Object.const_defined?(classified_attr)

      valid_action?(:new) &&
        show_action?(:new, classified_attr.constantize.new)
    end

    def allow_resource_link?(resource)
      return false if SIDEBAR_ONLY_SUPER_ADMIN.include?(resource) && !current_user.super_admin?

      valid_action?(:index, resource) && show_action?(:index, model_from_resource(resource))
    end
  end
end
