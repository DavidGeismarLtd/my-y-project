class SuperAdmin
  class AdministratorsController < ApplicationController
    def index
      @administrators = Administrator.all
    end

    def reinvite
      admin = Administrator.find(params[:administrator_id])
      if admin.invite!
        flash[:success] = 'Invitation envoyée'
        redirect_to super_admin_administrators_path
      end
    end

    def masquerade
      admin = Administrator.find(params[:administrator_id])
      redirect_to administrator_masquerade_url(admin.id, domain: admin.account.domain, subdomain: admin.account.subdomain)
    end
  end
end
