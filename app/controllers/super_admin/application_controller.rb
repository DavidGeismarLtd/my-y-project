# frozen_string_literal: true

# application controller
class SuperAdmin
  class ApplicationController < ActionController::Base
    layout 'platform_admin'
    before_action :authenticate_super_admin!

    def store_super_admin_location!
      store_location_for(:super_admin, request.fullpath)
    end
  end
end
