module DeviseSuperAdmins
  class SessionsController < Devise::SessionsController
    layout 'platform_admin'
    def new
      super
    end

    def create
      super
    end
  end
end
