# frozen_string_literal: true

class DeviseUsers::SessionsController < Devise::SessionsController
  include DatalayerSupport

  def new
    flash[:success] = I18n.t('stripe_account_created.success') if params[:from_redirection] == 'stripe'
    super
  end

  def create
    if Collaborator.find_by(email: params[:user][:email])
      flash[:error] = I18n.t('devise.collaborators_excluded')
      return redirect_to root_path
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
