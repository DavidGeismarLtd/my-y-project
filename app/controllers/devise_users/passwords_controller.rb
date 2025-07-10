# frozen_string_literal: true

class DeviseUsers::PasswordsController < Devise::PasswordsController
  def create
    if Collaborator.find_by(email: params[:user][:email])
      flash[:error] = I18n.t('devise.collaborators_excluded')
      return redirect_to root_path
    end
    super
  end
end
