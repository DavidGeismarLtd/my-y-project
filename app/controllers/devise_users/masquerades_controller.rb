# frozen_string_literal: true

module DeviseUsers
  # Customisation of masquerade behaviour
  class MasqueradesController < Devise::MasqueradesController
    protected

    alias customer_masquerade? user_masquerade?
    alias manager_masquerade? user_masquerade?
    alias account_owner_masquerade? user_masquerade?

    def masquerade_authorize!
      target = find_masqueradable_resource
      return true if params[:action] == 'back'

      authorize(target, :masquerade?)
    end

    def after_masquerade_path_for(resource)
      root_url(domain: resource.account.domain, subdomain: resource.account.subdomain)
    end

    # def after_back_masquerade_path_for(resource)
    #   "/custom_url"
    # end
    #

    # def find_resource
    #   # FIXME
    #   masqueraded_resource_class.friendly.find(params[:id])
    # end
  end
end
