# frozen_string_literal: true

class DeviseUsers::SessionsController < Devise::SessionsController
  include DatalayerSupport

  def new
    flash[:success] = I18n.t('stripe_account_created.success') if params[:from_redirection] == 'stripe'
    super
  end

  def create
    if Collaborator.find_by(email: params[:user][:email])
      flash[:notice] =
        "Les comptes collaborateurs n'ont pas accès à la plateforme d'achat, veuillez vous rendre sur notre plateform de Elearning"
      return redirect_to new_user_session_path
    end
    super
  end

  def destroy
    # clear session if organization_owner
    if current_user.organization_owner?
      session["cart_#{current_tenant.id}"] = nil
      session["direct_buy_#{current_tenant.id}"] = nil
    end
    super
  end
end
