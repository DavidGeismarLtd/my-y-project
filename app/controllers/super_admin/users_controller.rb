class SuperAdmin
  class UsersController < ApplicationController
    def index
      @users = User.all
    end

    def reinvite
      user = User.find(params[:user_id])
      if user.invite!
        flash[:success] = 'Invitation envoyée'
        redirect_to super_admin_users_path
      end
    end

    def masquerade
      user = User.find(params[:user_id])
      redirect_to user_masquerade_url(user.id, domain: user.account.domain, subdomain: user.account.subdomain)
    end
  end
end
