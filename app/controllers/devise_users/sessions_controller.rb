module DeviseUsers
  class SessionsController < Devise::SessionsController
    def new
      super
    end

    def create
      if current_administrator
        flash[:error] = I18n.call('devise.failure.user.already_authenticated_as_admin')
        redirect_to new_user_session_path and return
      end
      super
    end
  end
end
