# frozen_string_literal: true

module Admin
  module NavigationHelper
    SIDEBAR_ONLY_SUPER_ADMIN = %w[accounts].freeze

    def allow_resource_link?(resource)
      return false if SIDEBAR_ONLY_SUPER_ADMIN.include?(resource) && !current_user.super_admin?

      valid_action?(:index, resource) && show_action?(:index, model_from_resource(resource))
    end
  end
end
