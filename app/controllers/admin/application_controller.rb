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
    include PunditRescue
    include TenantSetter
    include ShopIdentification
    include DomainIdentification
    include Administrate::Punditize
    include AdminLocaleHandler
    include AdminRedirectionSupport
    before_action :set_translation_locale, only: %i[show edit update]
    helper 'admin/navigation'
    helper 'admin/switch_translation_version'
    helper :masquerades_url

    def scoped_resource
      resource_class.includes([:account])
    end
    
    def update
      Mobility.with_locale @translation_locale do
        super
      end
    end

    protected

    def set_translation_locale
      @translation_locale = params[:translation_locale]&.to_sym || current_tenant.default_locale.to_sym
    end
  end
end
