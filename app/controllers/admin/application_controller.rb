# All Administrate controllers inherit from this
# `Administrate::ApplicationController`, making it the ideal place to put
# authentication logic or other before_actions.
#
# If you want to add pagination or other controller-level concerns,
# you're free to overwrite the RESTful controller actions.
module Admin
  # admin application controller
  class ApplicationController < Administrate::ApplicationController
    before_action :authenticate_user!
    include FriendlyIdDisabler
    include PunditRescue
    include TenantSetter
    include ShopIdentification
    include DomainIdentification
    include Administrate::Punditize
    include AdminLocaleHandler
    helper FlashHelper
    before_action :check_admin_access
    # before_action :set_variant_based_on_lms
    before_action :set_translation_locale, only: %i[show edit update]
    helper 'svg_icon'
    helper 'app_styles'
    helper 'color'
    helper 'admin/navigation'
    helper 'admin/translations'
    helper 'admin/errors'
    helper 'admin/collection'
    helper 'language'
    helper 'tours'
    helper 'application'
    helper_method :should_display_attribute?, :should_hide_attribute?, :page_translatable_attributes,
                  :stimulus_controller_name, :is_translatable_attribute?

    def scoped_resource
      # def scoped_resource
      if current_user.super_admin?
        ActsAsTenant.without_tenant do
          resource_class.includes([:account]).order(created_at: :desc)
        end
      else
        resource_class.includes([:account]).order(created_at: :desc)
      end
    end

    def stimulus_controller_name(klass)
      klass.to_s.gsub('::', '--').underscore.dasherize
    end

    def create
      Mobility.with_locale @translation_locale do
        super
      end
    end

    def update
      Mobility.with_locale @translation_locale do
        super
      end
    end

    # change to import_lms
    def import_from_lms
      if current_tenant.lms_credentials_present?
        ImportLmsResourcesJob.perform_later(
          current_tenant.id
        )
        flash[:alert] = I18n.t('admin.programs.import.wait')
      else
        flash[:error] = I18n.t(
          'admin.programs.import.errors.no_creds'
        )
      end
      redirect_to '/admin'
    end

    def should_hide_attribute?(attribute, resource = nil)
      return attribute.options[:hide_attribute_if].call(resource) if attribute.options[:hide_attribute_if]

      false
    end

    # whitelist approach
    def should_display_attribute?(attribute, resource = nil)
      return attribute.options[:display_attribute_if].call(resource) if attribute.options[:display_attribute_if]

      true
    end

    def page_translatable_attributes(page)
      page.attributes.values.flatten.select do |attr|
        translatable_attributes(page.resource.class).include?(attr.attribute.to_s)
      end
    end

    def is_translatable_attribute?(attribute, resource)
      attribute = if attribute.respond_to?(:attribute)
                    attribute.attribute
                  else
                    attribute
                  end
      translatable_attributes(resource.class).include?(attribute.to_s)
    end

    def translatable_attributes(resource_class)
      @translatable_attributes ||= if resource_class.respond_to?(:translatable_attributes)
                                     resource_class.translatable_attributes
                                   else
                                     []
                                   end
    end

    def set_variant_based_on_lms
      account = current_tenant
      return unless account

      variant_name = account.lms_type

      request.variant = variant_name.to_sym
      # Rails will use the default `show.html.erb` if the variant template does not exist
    end

    def check_admin_access
      if current_user.admin? && current_user.account_id == current_tenant.id
        true
      else
        flash[:error] = I18n.t('admin.errors.access_denied')
        redirect_to root_path
      end
    end

    def after_resource_created_path(requested_resource)
      [namespace, requested_resource.class]
    end
    
    def after_resource_updated_path(requested_resource)
      [namespace, requested_resource.class]
    end
    

    protected

    def set_translation_locale
      @translation_locale = params[:translation_locale]&.to_sym || current_tenant.default_locale.to_sym
    end
  end
end
