# frozen_string_literal: true

class DeviseUsers::SessionsController < Devise::SessionsController
  include DatalayerSupport
  before_action :check_sign_in_enabled, only: %i[new create]

  def new
    flash[:success] = I18n.t('stripe_account_created.success') if params[:from_redirection] == 'stripe'
    super
  end

  def create
    if Collaborator.find_by(email: params[:user][:email])
      flash[:error] = I18n.t('devise.collaborators_excluded')
      return redirect_to root_path
    end
    self.resource = warden.authenticate!(auth_options)
    sign_in(resource_name, resource)
    yield resource if block_given?
    flash.delete(:notice)  # This removes the success message
    respond_with resource, location: after_sign_in_path_for(resource)
  end

  def new_admin
    self.resource = User.new
  end

  def create_admin
    user = User.find_by(email: params[:user][:email])
    if user&.is_a?(Manager) || user&.is_a?(AccountOwner)
      sign_in(user)
      redirect_to admin_root_path, notice: I18n.t('devise.sessions.signed_in')
    else
      flash[:error] = I18n.t('devise.sessions.unauthorized')
      redirect_to new_admin_session_path
    end
  end

  def destroy
    # clear session if organization_owner
    if current_user.organization_owner?
      session["cart_#{current_tenant.id}"] = nil
      session["direct_buy_#{current_tenant.id}"] = nil
    end
    signed_out = Devise.sign_out_all_scopes ? sign_out : sign_out(resource_name)
    yield if block_given?

    respond_to do |format|
      format.turbo_stream { head :see_other, location: after_sign_out_path_for(resource_name) }
      format.html         { redirect_to after_sign_out_path_for(resource_name) }
      format.any          { head :no_content }
    end
  end


  private

  def check_sign_in_enabled
    return if @catalog.signin_enabled?

    flash[:error] = I18n.t('devise.registrations.alerts.signin_not_enabled')
    if @catalog.access_type_private?
      render plain: 'This catalog is private and requires authentication', status: 401
    else
      redirect_to root_path
    end
  end
end
