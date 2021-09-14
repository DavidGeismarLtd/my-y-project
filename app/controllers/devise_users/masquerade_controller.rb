# frozen_string_literal: true

module DeviseUsers
  # Customisation of masquerade behaviour
  class MasqueradesController < Devise::MasqueradesController
    protected

    def masquerade_authorize!
      authorize(User, :masquerade?) unless params[:action] == 'back'
    end

    def after_masquerade_path_for(_resource)
      # FIXME
      '/it-works'
    end

    # def after_back_masquerade_path_for(resource)
    #   "/custom_url"
    # end
    #

    def find_resource
      # FIXME
      masqueraded_resource_class.friendly.find(params[:id])
    end
  end
end
