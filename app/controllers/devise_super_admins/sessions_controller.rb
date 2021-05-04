module DeviseSuperAdmins
  class SessionsController < Devise::SessionsController
    layout 'platform_admin'
    def new
      super
    end

    def after_sign_in_path_for(_resource)
      super_admin_users_path
    end

    def create
      super
    end
  end
end
