# frozen_string_literal: true

module Admin
  module NavigationHelper
    WEBSITE_ONLY_RESOURCES = %w[faq_items].freeze
    SIDEBAR_NO_DISPLAY = %w[courses_programs].freeze

    def allow_resource_link?(resource)
      return false if website_banned_resource?(resource)

      valid_action?(:index, resource) && show_action?(:index, model_from_resource(resource))
    end

    # FIXME: -> This Shinanigan can be handled in the policies
    # If the index? is false -> It does not display in the sidebar
    def website_banned_resource?(resource)
      return false unless WEBSITE_ONLY_RESOURCES.include?(resource) || SIDEBAR_NO_DISPLAY.include?(resource)

      !current_tenant.has_active_site?
    end
  end
end
