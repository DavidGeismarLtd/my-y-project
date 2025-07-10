class UsersController < ApplicationController
  def show
    @accessible_registrations = current_user.registrations.access_status_granted
  end

  def destroy
    user = User.find(params[:id])
    if user
      authorize(user)
      user.destroy
      flash[:success] = I18n.t('user.delete.success')
      redirect_to root_path
    end
  end

  def edit; end

  def update
    current_user.assign_attributes(user_params)
    current_user.lms_email = current_user.email if current_user.email_changed? && current_user.registrations.blank?

    if current_user.save
      flash[:success] = I18n.t('views.users.update.success')
      redirect_to profile_path
    else
      render :show
    end
  end

  def user_params
    params.require(:user)
          .permit(
            :first_name,
            :last_name,
            :email
          )
  end
end
