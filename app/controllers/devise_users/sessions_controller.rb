module DeviseUsers
  class SessionsController < Devise::SessionsController
    def new
      super
    end

    def create
      if current_administrator
        flash[:error] = "Vous êtes déjà connecté en tant qu'admin, veuillez d'abord vous déconnecter"
        redirect_to new_user_session_path and return
      end
      super
    end
  end
end
