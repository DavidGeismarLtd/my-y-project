module DeviseAdministrators
  class SessionsController < Devise::SessionsController
    def new
      super
    end

    def create
      if current_user
        flash[:error] = "Vous êtes déjà connecté en tant qu'utilisateur, veuillez d'abord vous déconnecter"
        redirect_to new_administrator_session_path and return
      end
      super
    end
  end
end
