module DeviseAdministrators
  class SessionsController < Devise::SessionsController
    def new
      super
    end

    def create
      if current_user
        flash[:error] = I18n.t(
          'devise.failure.administrator.already_authenticated_as_user'
        )
        redirect_to new_administrator_session_path and return
      end
      super
    end
  end
end
