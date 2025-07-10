module Test
  class SessionsController < ApplicationController
    skip_before_action :authenticate_user!, only: [:create]
    skip_before_action :verify_authenticity_token, only: [:create]
    skip_before_action :set_locale, only: [:create]
    skip_before_action :set_currency, only: [:create]
    skip_before_action :set_datalayer_actions, only: [:create]
    skip_before_action :set_global_editables, only: [:create]
    skip_before_action :store_user_location!, only: [:create]
    skip_before_action :redirect_to_maintenance_path_if_maintenance_mode?
    def create
      vars = params.permit(session_vars: {})
      vars[:session_vars].each do |var, value|
        session[var] = value
      end
      head :created
    end
  end
end
