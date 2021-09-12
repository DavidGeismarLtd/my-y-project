module SuperAdmin
  class UsersController < ApplicationController
    def index
      authorize :super_admin_dashboard, :index?
      @users = User.all
    end

    def reinvite
      authorize :super_admin_dashboard, :reinvite?
      user = User.find(params[:user_id])
      if user.invite!
        flash[:success] = 'Invitation envoyée'
        redirect_to super_admin_users_path
      end
    end

    def masquerade
      authorize :super_admin_dashboard, :masquerade?
      user = User.find(params[:user_id])
      store_super_admin_location!
      redirect_to user_masquerade_url(user.id, domain: user.account.domain, subdomain: user.account.subdomain)
    end
  end
end
