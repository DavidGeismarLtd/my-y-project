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

    helper 'admin/navigation'
    helper 'admin/translation'
    helper 'admin/mobility_translation'
    helper :masquerades_url

    def scoped_resource
      resource_class.includes([:account])
    end
  end
end
