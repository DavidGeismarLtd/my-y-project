# frozen_string_literal: true

module Admin
  module NavigationHelper
    SIDEBAR_ONLY_SUPER_ADMIN = %w[accounts users].freeze

    def show_has_many_new_button?(field)
      classified_attr = field.attribute.to_s.singularize.classify
      return false unless Object.const_defined?(classified_attr)

      authorized_action?(classified_attr.constantize.new, :new)
    end

    def allow_resource_link?(resource)
      return false if SIDEBAR_ONLY_SUPER_ADMIN.include?(resource) && !current_user.super_admin?

      true
    end
  end
end
