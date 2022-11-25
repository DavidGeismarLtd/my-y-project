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
    include AdminRedirectionSupport
    before_action :set_translation_locale, only: %i[show edit update]
    helper 'admin/navigation'
    helper :masquerades_url

    def scoped_resource
      resource_class.includes([:account])
    end

    def update
      Mobility.with_locale @translation_locale do
        super
      end
    end

    def import_360
      global_config = current_tenant.global_config
      if global_config.learning_api_key.blank? || global_config.learning_company_id.blank?
        flash[:error] = I18n.t(
          'admin.programs.import.errors.no_creds'
        )
      else
        ImportLmsResourcesJob.perform_later(
          current_tenant.id
        )
        flash[:alert] = I18n.t('admin.programs.import.wait')
      end
      redirect_to '/admin'
    end

    protected

    def set_translation_locale
      @translation_locale = params[:translation_locale]&.to_sym || current_tenant.default_locale.to_sym
    end
  end
end
